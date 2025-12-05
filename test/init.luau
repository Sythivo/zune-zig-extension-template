--!strict

local task = zune.task;

local math_ext = require("./src")

print(math_ext)

print(math_ext.add(3.2, 4.5))
task.spawn(function()
    math_ext.add(false :: any, 4.5)
end)