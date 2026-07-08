--@author: mm
--@date: 2016-12-26

--pre decl
-- local Drequire = Drequire
-- local Dprint = Dprint

-- local table = table
-- local math = math
-- local cc = cc
local PathLine = Drequire("game.general.PathLine")
local numPerRow = 7

--class
local LinePath = class{"LinePath"}

--fields
LinePath.m_currentPathLines = nil --CCSafeObject<CCArray> 
LinePath.m_allLines = nil --map<int, CCArray*>
LinePath.m_startLines = nil --CCSafeObject<CCArray> 
LinePath.m_pathWalkOver = false --bool

--functions
function LinePath:create(starts, ends, relation) --LinePath*/vector<CCPoint>,vector<CCPoint>,vector<bool>
    local ret = LinePath.new()
    if (ret and ret:init(starts, ends, relation)) then
        --
    else
        ret = nil
    end
    return ret
end

function LinePath:init(starts, ends, relation) --bool|see up
    self.m_currentPathLines = {} --CCArray:create()
    self.m_allLines = {} --clear()
    self.m_startLines = {} --CCArray:create()
    self.m_pathWalkOver = false
    self:generatePath(starts, ends, relation)
    return true
end

function LinePath:getCurrentPathLine() --CCSafeObject<CCArray>|
    return self.m_currentPathLines
end


function LinePath:generatePath(starts, ends, relation)
    local starts_size = #starts
    local ends_size = #ends

    if (starts_size > 1 and ends_size > 1) then
        -- CCLOG("path error")
        self.m_pathWalkOver = true
        return
    end
    if (starts_size == 0 or ends_size == 0) then
        -- CCLOG("path empty error")
        self.m_pathWalkOver = true
        return
    end

    -- Dprint("LinePath:generatePath starts size=", starts_size, ", ends size=", ends_size)

    local startIndex = 0
    local endIndex = 0
    while startIndex < starts_size do
        endIndex = 0
        local startPt = starts[startIndex + 1]
        -- Dprint("LinePath:generatePath startIndex=", startIndex, ", startPt=", startPt)
        while endIndex < ends_size do
            local endPt = ends[endIndex + 1]
            local flag = relation[endIndex + 1]
            local lineStart = PathLine:create()
            lineStart.startPt = cc.p(startPt.x, 0)
            lineStart.endPt = cc.p(startPt.x, 1)
            lineStart.endY = endPt.y
            if (not lineStart.isOpen) then
                lineStart.isOpen = flag
            end
            self:addLineToMap(lineStart)
            if (endIndex == 0) then
                table.insert(self.m_startLines, lineStart)
            end
            local lineStartX = startPt.x
            local lineEndX = endPt.x
            while (lineStartX ~= lineEndX) do
                local line = PathLine:create()
                line.startPt = cc.p(lineStartX, 1)
                if (lineStartX > lineEndX) then
                    lineStartX = lineStartX - 1
                else
                    lineStartX = lineStartX + 1
                end
                line.endPt = cc.p(lineStartX, 1)
                line.endY = endPt.y
                line.isOpen = flag
                self:addLineToMap(line)
            end
            
            local lineEnd = PathLine:create()
            lineEnd.startPt = cc.p(endPt.x, 1)
            lineEnd.endPt = cc.p(endPt.x, 2)
            lineEnd.endY = endPt.y
            lineEnd.isOpen = flag

            self:addLineToMap(lineEnd)

            endIndex = endIndex + 1
        end

        startIndex = startIndex + 1
    end
end

function LinePath:addLineToMap(line) --void|PathLine*
    local x = line.startPt.x
    local y = line.startPt.y
    local index = x + numPerRow * y
    local it = self.m_allLines[index] --CCArray*
    local floor = math.floor
    if (it ~= nil) then
        for k, tmp in pairs(it) do
            if(
                floor(tmp.startPt.x) == floor(line.startPt.x) and
                floor(tmp.startPt.y) == floor(line.startPt.y) and
                floor(tmp.endPt.x) == floor(line.endPt.x) and
                floor(tmp.endPt.y) == floor(line.endPt.y)
               ) 
            then
                return
            end
        end
        table.insert(it, line)
    else
        local arr = {}
        table.insert(arr, line)
        self.m_allLines[index] = arr
    end
end

function LinePath:next()
    if (#self.m_currentPathLines == 0) then
        for i = 1, #self.m_startLines, 1 do
            table.insert(self.m_currentPathLines, self.m_startLines[i])
        end
    else
        local tmp = {} --CCArray*
        for i = 1, #self.m_currentPathLines, 1 do
            local line = self.m_currentPathLines[i] --PathLine*
            local endX = line.endPt.x
            local endY = line.endPt.y
            local index = endX + numPerRow * endY
            local it = self.m_allLines[index]
            if(it ~= nil) then
                for i = 1, #it, 1 do
                    table.insert(tmp, it[i])
                end
            end
        end

        self.m_currentPathLines = {}
        for i = 1, #tmp, 1 do
            table.insert(self.m_currentPathLines, tmp[i])
        end
        if (#self.m_currentPathLines == 0) then
            self.m_pathWalkOver = true
        end
        tmp = nil
    end
end

return LinePath




