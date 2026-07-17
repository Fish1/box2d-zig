const std = @import("std");

test "basic test" {
    const box2d = @import("box2d");
    const x: box2d.b2AABB = .{
        .lowerBound = .{
            .x = 1,
            .y = 1,
        },
        .upperBound = .{
            .x = 2,
            .y = 2,
        },
    };

    try std.testing.expect(x.lowerBound.x == 1);
    try std.testing.expect(x.lowerBound.y == 1);
    try std.testing.expect(x.upperBound.x == 2);
    try std.testing.expect(x.upperBound.y == 2);
}

test "basic test 2" {
    const box2d = @import("box2d");
    var world_definition = box2d.b2DefaultWorldDef();
    world_definition.gravity = .{
        .x = 0.0,
        .y = -10.0,
    };
    const world_id = box2d.b2CreateWorld(&world_definition);

    // START CREATE GROUND
    var ground_definition = box2d.b2DefaultBodyDef();
    ground_definition.position = .{
        .x = 0.0,
        .y = -10.0,
    };
    const ground_id = box2d.b2CreateBody(world_id, &ground_definition);

    const ground_box = box2d.b2MakeBox(50.0, 10.0);
    const ground_shape_definition = box2d.b2DefaultShapeDef();
    _ = box2d.b2CreatePolygonShape(ground_id, &ground_shape_definition, &ground_box);
    // END CREATE GROUND

    // START CREATE BODY
    var body_definition = box2d.b2DefaultBodyDef();
    body_definition.type = box2d.b2_dynamicBody;
    body_definition.position = .{
        .x = 0.0,
        .y = 4.0,
    };
    const body_id = box2d.b2CreateBody(world_id, &body_definition);
    const dynamic_box = box2d.b2MakeBox(1.0, 1.0);
    var shape_definition = box2d.b2DefaultShapeDef();
    shape_definition.density = 1.0;
    shape_definition.material.friction = 0.3;
    _ = box2d.b2CreatePolygonShape(body_id, &shape_definition, &dynamic_box);
    // END CREATE BODY

    const time_step = 1.0 / 60.0;
    const sub_step_count = 4;
    for (0..90) |_| {
        box2d.b2World_Step(world_id, time_step, sub_step_count);
        const position = box2d.b2Body_GetPosition(body_id);
        const rotation = box2d.b2Body_GetRotation(body_id);
        std.debug.print(
            "{} {} {}\n",
            .{ position.x, position.y, box2d.b2Rot_GetAngle(rotation) },
        );
    }
}
