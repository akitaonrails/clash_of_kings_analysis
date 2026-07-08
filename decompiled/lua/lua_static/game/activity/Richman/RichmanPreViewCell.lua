-- @Author:fenghaibin 
-- @Date: 2022-03-11
-- @Description: cok大富翁活动 奖励预览cell

local RichmanPreViewCell = class("RichmanPreViewCell", cc.TableViewCell)
-- 351388=白色品质奖励
-- 351389=绿色品质奖励
-- 351390=蓝色品质奖励
-- 351391=紫色品质奖励
-- 351392=橙色品质奖励
-- 351393=金色品质奖励
local TxtTbl = {'351393','351392','351391','351390','351389','351388'}
local iconCellWidth = 80
local Lattice_Color_Count = 6
function RichmanPreViewCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"RichmanPreViewCell.ccbi",0,nil,true)
end

function RichmanPreViewCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.Richman.RichmanMgr").getInstance()
    end
    return self.m_mgrIns
end

function RichmanPreViewCell:refreshCell( info, idx )
    if table.isNilOrEmpty(info) then
        return
    end

    local spriteFrameName = table.concat({"Richman_cellbg", Lattice_Color_Count-idx-1, ".png"})
    local picFrame = CCLoadSprite:call("getSF", spriteFrameName)
    if picFrame then
        self.ui.m_bg1:setSpriteFrame(picFrame)
        self.ui.m_bg1:setPreferredSize(cc.size(555, 60))
    end

    local offset_y = 60 + math.ceil(#info / 5) * 100
    self.ui.m_root:setPositionY(offset_y)
    self.ui.m_tittle:setString(getLang(TxtTbl[idx+1]))

    self.ui.m_iconNode:removeAllChildren()
    local start_x = 85
    local start_y = -10
    for idx,itemData in ipairs(info) do
        local c_x = start_x + (idx - 1) % 5 * 90
        local c_y = start_y - math.ceil(idx / 5) * 100
        local itemNode = self:createItemNode(itemData)
        itemNode:setPosition(cc.p(c_x, c_y))
        self.ui.m_iconNode:addChild(itemNode)
    end
end

function RichmanPreViewCell:createItemNode(itemData)
    local baseNode = cc.Node:create()

    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)

    -- 物品node
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)

    local bg = CCLoadSprite:call("createScale9Sprite", "technology_11.png")
    bg:setContentSize(cc.size(100, 24))
    bg:setPositionY(14-iconCellWidth*0.5)
    baseNode:addChild(bg)

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(iconCellWidth*0.5 - 5, 14 - iconCellWidth*0.5))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    baseNode:addChild(numLabel)
    LibaoCommonFunc.createItemInfoShow(itemData, iconNode, iconCellWidth-10, nil, numLabel, nil, true)

    return baseNode
end

return RichmanPreViewCell