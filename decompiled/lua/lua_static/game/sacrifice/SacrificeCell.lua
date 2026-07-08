--@author: mm
--@date: 2017-01-11

--pre decl
-- local Drequire = Drequire
-- local Dprint = Dprint

-- local math = math
-- local WorldResourceType = WorldResourceType
-- local GlobalData = GlobalData
-- local FunBuildController = FunBuildController

--class
local SacrificeCell = class("SacrificeCell",
    function()
        -- return cc.LayerColor:create()
        return cc.Layer:create()
    end
)

--fields
SacrificeCell.m_type = 0 --int
SacrificeCell.m_cellNode = nil 

--functions
function SacrificeCell:create(type, multiple, fortuneColor) -- SacrificeCell-int
    local view = SacrificeCell.new()
    if view:initView(type, multiple, fortuneColor) == false then
        return nil
    end
    return view
end

function SacrificeCell:initView(type, multiple, fortuneColor)
    self.m_cellNode = CCNode:create()
    self:addChild(self.m_cellNode)

    self:setData(type, multiple, fortuneColor)

    return true
end

function SacrificeCell:setData(type, multiple, fortuneColor)
    local SacrificeOneCell = Drequire("game.sacrifice.SacrificeOneCell")
    local fbc = FunBuildController:call("getInstance")

    self.m_type = type
    self.m_cellNode:removeAllChildren()
    if (self.m_type==0) then
        local cell = SacrificeOneCell:create(WorldResourceType.Wood,multiple[WorldResourceType.Wood + 1], fortuneColor)
        self.m_cellNode:addChild(cell)
        cell:setTag(99)
        local cell1 = SacrificeOneCell:create(WorldResourceType.Food, multiple[WorldResourceType.Food + 1], fortuneColor)
        self.m_cellNode:addChild(cell1)
--//        if (CCCommonUtils:isIosAndroidPad()) {
--//            cell1:setPositionX(748)
--//        }
--//        else
            cell1:setPositionX(319)
        cell1:setTag(100)
    elseif(self.m_type==1) then
        local info = GlobalData:call("shared"):getProperty("sacrificeInfo")
        if (info:getProperty("isSteelOpen") == true) then
            local mlv = fbc:call("getMainCityLv")
            if mlv >= fbc:getProperty("building_base_k3") then
                local cell = SacrificeOneCell:create(WorldResourceType.Iron, multiple[WorldResourceType.Iron + 1], fortuneColor)
                self.m_cellNode:addChild(cell)
                cell:setTag(99)
                if mlv >= fbc:getProperty("building_base_k4") then
                    local cell1 = SacrificeOneCell:create(WorldResourceType.Stone, multiple[WorldResourceType.Stone + 1], fortuneColor)
                    self.m_cellNode:addChild(cell1)
--//                    if (CCCommonUtils:isIosAndroidPad()) {
--//                        cell1:setPositionX(748)
--//                    }
--//                    else
                        cell1:setPositionX(319)
                    cell1:setTag(100)
                else
                    local cell1 = SacrificeOneCell:create(WorldResourceType.Silver, multiple[WorldResourceType.Silver + 1], fortuneColor)
                    self.m_cellNode:addChild(cell1)
--//                    if (CCCommonUtils:isIosAndroidPad()) {
--//                        cell1:setPositionX(748)
--//                    }
--//                    else
                        cell1:setPositionX(319)
                    cell1:setTag(100)
                end
            else
                local cell = SacrificeOneCell:create(WorldResourceType.Silver, multiple[WorldResourceType.Silver + 1], fortuneColor)
                self.m_cellNode:addChild(cell)
                cell:setTag(99)
                local cell1 = SacrificeOneCell:create(WorldResourceType.Iron, multiple[WorldResourceType.Iron + 1], fortuneColor)
                self.m_cellNode:addChild(cell1)
--//                if (CCCommonUtils:isIosAndroidPad()) {
--//                    cell1:setPositionX(748)
--//                }
--//                else
                    cell1:setPositionX(319)
                cell1:setTag(100)
            end
        else
            local cell = SacrificeOneCell:create(WorldResourceType.Iron, multiple[WorldResourceType.Iron + 1], fortuneColor)
            self.m_cellNode:addChild(cell)
            cell:setTag(99)
            local cell1 = SacrificeOneCell:create(WorldResourceType.Stone, multiple[WorldResourceType.Stone + 1], fortuneColor)
            self.m_cellNode:addChild(cell1)
--//            if (CCCommonUtils:isIosAndroidPad()) {
--//                cell1:setPositionX(748)
--//            }
--//            else
                cell1:setPositionX(319)
            cell1:setTag(100)
        end
    elseif(self.m_type==2) then
        local mlv = fbc:call("getMainCityLv")
        if mlv >= fbc:getProperty("building_base_k4") then
            local cell = SacrificeOneCell:create(WorldResourceType.Silver, multiple[WorldResourceType.Silver + 1], fortuneColor)
            self.m_cellNode:addChild(cell)
            cell:setTag(99)
        else
            local cell = SacrificeOneCell:create(WorldResourceType.Stone, multiple[WorldResourceType.Stone] + 1, fortuneColor)
            self.m_cellNode:addChild(cell)
            cell:setTag(99)
        end
    end
end

return SacrificeCell

