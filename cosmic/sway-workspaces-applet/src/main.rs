use cosmic::{
    Element, Task, Theme, app,
    applet::cosmic_panel_config::PanelAnchor,
    iced::core::{Background, Border},
    iced::{
        Alignment, Length, Limits, Subscription,
        futures::SinkExt,
        widget::{button, column, row},
    },
    theme::iced::Button,
    widget::{Id, autosize, container, space},
};
use serde::Deserialize;
use std::{process::Stdio, sync::LazyLock, time::Duration};
use tokio::{
    io::{AsyncBufReadExt, BufReader},
    process::Command,
};

const APP_ID: &str = "com.nicolas.SwayWorkspaces";
const WORKSPACE_NAMES: [&str; 10] = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "10"];

static AUTOSIZE_MAIN_ID: LazyLock<Id> = LazyLock::new(|| Id::new("sway-workspaces"));

#[derive(Debug, Clone, Deserialize)]
struct SwayWorkspace {
    name: String,
    focused: bool,
    urgent: bool,
}

#[derive(Debug, Clone)]
enum Message {
    Workspaces(Vec<SwayWorkspace>),
    SelectWorkspace(String),
    Ignore,
}

struct SwayWorkspacesApplet {
    core: cosmic::app::Core,
    workspaces: Vec<SwayWorkspace>,
    layout: Layout,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Layout {
    Row,
    Column,
}

impl cosmic::Application for SwayWorkspacesApplet {
    type Message = Message;
    type Executor = cosmic::SingleThreadExecutor;
    type Flags = ();

    const APP_ID: &'static str = APP_ID;

    fn init(core: cosmic::app::Core, _flags: Self::Flags) -> (Self, app::Task<Self::Message>) {
        let layout = match core.applet.anchor {
            PanelAnchor::Top | PanelAnchor::Bottom => Layout::Row,
            PanelAnchor::Left | PanelAnchor::Right => Layout::Column,
        };

        (
            Self {
                core,
                workspaces: Vec::new(),
                layout,
            },
            Task::none(),
        )
    }

    fn core(&self) -> &cosmic::app::Core {
        &self.core
    }

    fn core_mut(&mut self) -> &mut cosmic::app::Core {
        &mut self.core
    }

    fn update(&mut self, message: Self::Message) -> app::Task<Self::Message> {
        match message {
            Message::Workspaces(workspaces) => self.workspaces = workspaces,
            Message::SelectWorkspace(name) => {
                return cosmic::task::future(async move {
                    select_workspace(name).await;
                    Message::Ignore
                });
            }
            Message::Ignore => {}
        }

        Task::none()
    }

    fn view(&self) -> Element<'_, Self::Message> {
        let horizontal = matches!(self.layout, Layout::Row);
        let suggested_total = self.core.applet.suggested_size(true).0
            + self.core.applet.suggested_padding(true).1 * 2;
        let suggested_window_size = self.core.applet.suggested_window_size();

        let buttons = WORKSPACE_NAMES.into_iter().map(|name| {
            let state = self
                .workspaces
                .iter()
                .find(|workspace| workspace.name == name);
            let active = state.is_some_and(|workspace| workspace.focused);
            let urgent = state.is_some_and(|workspace| workspace.urgent);
            let content = self.core.applet.text(name).font(cosmic::font::bold());

            let (width, height) = if horizontal {
                (suggested_total as f32, suggested_window_size.1.get() as f32)
            } else {
                (suggested_window_size.0.get() as f32, suggested_total as f32)
            };
            let content = row!(content, space::vertical().height(Length::Fixed(height)))
                .align_y(Alignment::Center);
            let content = column!(content, space::horizontal().width(Length::Fixed(width)))
                .align_x(Alignment::Center);

            button(content)
                .padding(0)
                .on_press(Message::SelectWorkspace(name.to_owned()))
                .class(workspace_style(active, urgent))
                .into()
        });

        let section: Element<_> = match self.layout {
            Layout::Row => row(buttons).spacing(0).into(),
            Layout::Column => column(buttons).spacing(0).into(),
        };

        autosize::autosize(container(section).padding(0), AUTOSIZE_MAIN_ID.clone())
            .limits(Limits::NONE.min_width(1.).min_height(1.))
            .into()
    }

    fn subscription(&self) -> Subscription<Self::Message> {
        Subscription::run(|| {
            cosmic::iced::stream::channel(
                1,
                |mut sender: futures::channel::mpsc::Sender<Message>| async move {
                    let _ = sender
                        .send(Message::Workspaces(read_workspaces().await))
                        .await;

                    loop {
                        let Ok(mut child) = Command::new("swaymsg")
                            .args(["-m", "-t", "subscribe", "[\"workspace\"]"])
                            .stdout(Stdio::piped())
                            .spawn()
                        else {
                            tokio::time::sleep(Duration::from_secs(1)).await;
                            continue;
                        };

                        let Some(stdout) = child.stdout.take() else {
                            tokio::time::sleep(Duration::from_secs(1)).await;
                            continue;
                        };

                        let mut lines = BufReader::new(stdout).lines();
                        while let Ok(Some(_)) = lines.next_line().await {
                            let _ = sender
                                .send(Message::Workspaces(read_workspaces().await))
                                .await;
                        }

                        let _ = child.wait().await;
                        tokio::time::sleep(Duration::from_secs(1)).await;
                    }
                },
            )
        })
    }

    fn style(&self) -> Option<cosmic::iced::theme::Style> {
        Some(cosmic::applet::style())
    }
}

fn workspace_style(active: bool, urgent: bool) -> Button {
    Button::Custom(Box::new(move |theme: &Theme, status| {
        let cosmic = theme.cosmic();
        let background = if active {
            Some(Background::Color(cosmic.accent_button.base.into()))
        } else if urgent {
            Some(Background::Color(cosmic.destructive_button.base.into()))
        } else {
            None
        };
        let text_color = if active {
            cosmic.accent_button.on.into()
        } else if urgent {
            cosmic.destructive_button.on.into()
        } else {
            theme.current_container().component.on.into()
        };
        let appearance = button::Style {
            background,
            border: Border {
                radius: 0.0.into(),
                ..Default::default()
            },
            border_radius: 0.0.into(),
            text_color,
            ..button::Style::default()
        };

        match status {
            button::Status::Hovered if !active && !urgent => button::Style {
                background: Some(Background::Color(
                    theme.current_container().component.hover.into(),
                )),
                ..appearance
            },
            _ => appearance,
        }
    }))
}

async fn read_workspaces() -> Vec<SwayWorkspace> {
    let Ok(output) = Command::new("swaymsg")
        .args(["-t", "get_workspaces", "-r"])
        .output()
        .await
    else {
        return Vec::new();
    };

    serde_json::from_slice(&output.stdout).unwrap_or_default()
}

async fn select_workspace(name: String) {
    let _ = Command::new("swaymsg")
        .args(["workspace", "number", &name])
        .status()
        .await;
}

fn main() -> cosmic::iced::Result {
    cosmic::applet::run::<SwayWorkspacesApplet>(())
}
