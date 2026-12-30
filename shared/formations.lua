-- Formations are lists of { x, z, y }: x = right, z = up, y = depth, in metres around the show centre.
Formations = {}
local pi, sin, cos, sqrt, floor = math.pi, math.sin, math.cos, math.sqrt, math.floor

-- 5x7 font, one number per row (bit 4 = left column)
local FONT = {
    A={14,17,17,31,17,17,17}, B={30,17,17,30,17,17,30}, C={14,17,16,16,16,17,14}, D={30,17,17,17,17,17,30},
    E={31,16,16,30,16,16,31}, F={31,16,16,30,16,16,16}, G={14,17,16,23,17,17,15}, H={17,17,17,31,17,17,17},
    I={14,4,4,4,4,4,14}, J={7,2,2,2,2,18,12}, K={17,18,20,24,20,18,17}, L={16,16,16,16,16,16,31},
    M={17,27,21,21,17,17,17}, N={17,25,21,19,17,17,17}, O={14,17,17,17,17,17,14}, P={30,17,17,30,16,16,16},
    Q={14,17,17,17,21,18,13}, R={30,17,17,30,20,18,17}, S={15,16,16,14,1,1,30}, T={31,4,4,4,4,4,4},
    U={17,17,17,17,17,17,14}, V={17,17,17,17,17,10,4}, W={17,17,17,21,21,21,10}, X={17,17,10,4,10,17,17},
    Y={17,17,10,4,4,4,4}, Z={31,1,2,4,8,16,31},
    ['0']={14,17,19,21,25,17,14}, ['1']={4,12,4,4,4,4,14}, ['2']={14,17,1,2,4,8,31}, ['3']={31,2,4,2,1,17,14},
    ['4']={2,6,10,18,31,2,2}, ['5']={31,16,30,1,1,17,14}, ['6']={6,8,16,30,17,17,14}, ['7']={31,1,2,4,8,8,8},
    ['8']={14,17,17,14,17,17,14}, ['9']={14,17,17,15,1,2,12},
    ['!']={4,4,4,4,4,0,4}, ['?']={14,17,1,2,4,0,4}, ['.']={0,0,0,0,0,0,4}, ['-']={0,0,0,31,0,0,0},
    ["'"]={4,4,8,0,0,0,0}, ['&']={12,18,20,8,21,18,13}, [' ']={0,0,0,0,0,0,0},
}

-- Uppercases and drops anything the font cannot draw.
function Formations.Clean(text)
    local out = tostring(text or ''):upper():gsub("[^A-Z0-9 !%?%.%-'&|]", '')
    return out
end

local function textDots(text, n)
    local lines = {}
    for line in (Formations.Clean(text) .. '|'):gmatch('([^|]*)|') do
        if line:match('%S') and #lines < 3 then lines[#lines + 1] = line end
    end
    local dots, width = {}, 1
    for _, line in ipairs(lines) do width = math.max(width, #line * 6 - 1) end
    local cell = math.min(8.0, 170.0 / width)
    local lit = 0
    for _, line in ipairs(lines) do
        for c = 1, #line do
            for _, row in ipairs(FONT[line:sub(c, c)]) do
                for col = 0, 4 do if row & (16 >> col) ~= 0 then lit = lit + 1 end end
            end
        end
    end
    -- Short messages use several drones per font dot, so they are not thin.
    local k = math.max(1, math.min(3, floor(sqrt((n or 1) / math.max(1, lit)))))
    for l, line in ipairs(lines) do
        local left = -(#line * 6 - 1) / 2
        local top = (#lines * 9 - 2) / 2 - (l - 1) * 9
        for c = 1, #line do
            local glyph = FONT[line:sub(c, c)]
            for row = 1, 7 do
                for col = 0, 4 do
                    if glyph[row] & (16 >> col) ~= 0 then
                        for u = 0, k - 1 do
                            for v = 0, k - 1 do
                                dots[#dots + 1] = { (left + (c - 1) * 6 + col + u / k) * cell, (top - row + 1 - v / k) * cell, 0.0 }
                            end
                        end
                    end
                end
            end
        end
    end
    return dots
end

local function outline(corners, n)
    local lengths, total = {}, 0
    for i = 1, #corners do
        local a, b = corners[i], corners[i % #corners + 1]
        lengths[i] = sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
        total = total + lengths[i]
    end
    local pts, seg, passed = {}, 1, 0
    for i = 0, n - 1 do
        local d = total * i / n
        while d > passed + lengths[seg] do passed = passed + lengths[seg] seg = seg + 1 end
        local a, b, t = corners[seg], corners[seg % #corners + 1], (d - passed) / lengths[seg]
        pts[#pts + 1] = { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, 0.0 }
    end
    return pts
end

local shapes = {}
function shapes.ring(i, n)
    local outer = floor(n * 0.62)
    local r, k, m = 55.0, i, outer
    if i >= outer then r, k, m = 35.0, i - outer, n - outer end
    local a = 2 * pi * k / m
    return r * cos(a), r * sin(a), 0.0
end
function shapes.sphere(i, n)
    local y = 1 - 2 * (i + 0.5) / n
    local r, a = sqrt(1 - y * y), i * pi * (3 - sqrt(5))
    return 48 * r * cos(a), 48 * y, 48 * r * sin(a)
end
function shapes.spiral(i, n)
    local t = i / n
    local a, r = t * 6 * pi + (i % 3) * 2 * pi / 3, 6 + 52 * t
    return r * cos(a), r * sin(a), (t - 0.5) * 20
end
function shapes.helix(i, n)
    local t = (i // 2) / (n / 2)
    local a = t * 5 * pi + (i % 2) * pi
    return 25 * cos(a), (t - 0.5) * 100, 25 * sin(a)
end
function shapes.torus(i, n)
    local rows = 10
    local a, b = 2 * pi * (i // rows) / math.ceil(n / rows), 2 * pi * (i % rows) / rows
    local r = 42 + 14 * cos(b)
    return r * cos(a), 14 * sin(b), r * sin(a)
end
function shapes.wave(i, n)
    local cols = math.ceil(sqrt(n * 2))
    local x = ((i % cols) / (cols - 1) - 0.5) * 140
    local row = i // cols
    return x, sin(x / 18 + row / 3) * 10, (row - (n // cols) / 2) * 6
end

function Formations.Build(step, n, scale)
    local pts
    if step.shape == 'text' then
        pts = textDots(step.text, n)
    elseif step.shape == 'star' then
        local corners = {}
        for i = 0, 9 do
            local r, a = i % 2 == 0 and 58 or 24, pi / 2 + i * pi / 5
            corners[#corners + 1] = { r * cos(a), r * sin(a) }
        end
        pts = outline(corners, n)
    elseif step.shape == 'heart' then
        pts = {}
        for i = 0, n - 1 do
            local t = 2 * pi * i / n
            local k = (i % 3 == 0) and 2.4 or 3.3
            pts[#pts + 1] = { k * 16 * sin(t) ^ 3, k * (13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t)), 0.0 }
        end
    elseif step.shape == 'cube' then
        local v, pairsList, perEdge = 35, {}, n // 12
        for a = -1, 1, 2 do
            for b = -1, 1, 2 do
                pairsList[#pairsList + 1] = { { -1, a, b }, { 1, a, b } }
                pairsList[#pairsList + 1] = { { a, -1, b }, { a, 1, b } }
                pairsList[#pairsList + 1] = { { a, b, -1 }, { a, b, 1 } }
            end
        end
        pts = {}
        for _, e in ipairs(pairsList) do
            for i = 0, perEdge - 1 do
                local t = i / perEdge
                local p = {}
                for k = 1, 3 do p[k] = (e[1][k] + (e[2][k] - e[1][k]) * t) * v end
                pts[#pts + 1] = p
            end
        end
    else
        local fn = shapes[step.shape] or shapes.sphere
        pts = {}
        for i = 0, n - 1 do
            local x, z, y = fn(i, n)
            pts[#pts + 1] = { x, z, y }
        end
    end

    -- Sort so that drones cross each other less while changing formation.
    table.sort(pts, function(a, b)
        if a[1] ~= b[1] then return a[1] < b[1] end
        return a[2] < b[2]
    end)

    -- Exactly n entries. Spare drones wait dark; if there are too many points they are thinned evenly.
    local out, count = {}, #pts
    for i = 1, n do
        local p
        local lit = true
        if count >= n then
            p = pts[floor((i - 1) * count / n) + 1]
        elseif count > 0 then
            local j = floor((i - 1) * count / n)
            lit = i == 1 or j ~= floor((i - 2) * count / n)
            p = pts[j + 1]
        else
            p, lit = { 0.0, 0.0, 0.0 }, false
        end
        out[i] = { p[1] * scale, p[2] * scale, p[3] * scale, lit }
    end
    return out
end
