//! Radium - This file is part of this project
//! Copyright (C) 2027 Yegender Jangid
//!
//! This program is free software: you can redistribute it and/or modify
//! it under the terms of the GNU Lesser General Public License as published by
//! the Free Software Foundation, either version 3 of the License, or
//! (at your option) any later version.
//!
//! This program is distributed in the hope that it will be useful,
//! but WITHOUT ANY WARRANTY; without even the implied warranty of
//! MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
//! GNU Lesser General Public License for more details.
//!
//! You should have received a copy of the GNU Lesser General Public License
//! along with this program. If not, see <https://gnu.org>.
//!

const std = @import("std");
const rad = @import("radium");

const State = struct {
    win: rad.Window,
};

fn listener(app: *rad.Application, event: rad.Application.Events, data: *State) !void {
    switch (event) {
        .onLaunched => {
            data.* = .{
                .win = try .init(app),
            };
            try data.win.show();
        },
        .onDispatch => {
            if (data.win.shouldHide()) {
                app.quit();
            }
        },
        .onExit => {
            data.win.deinit();
        },
    }
}

pub fn main(init: std.process.Init) !void {
    var state: State = undefined;

    var app = try rad.Application.init(
        &state,
        listener,
        init.gpa,
        .{
            .id = "org.radium.app",
            .name = "Radium App",
        },
    );
    defer app.deinit(init.gpa);

    try app.run();
}
