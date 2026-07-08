-------------------------------------------- NewRecallActivityCell Start --------------------------------------------
local NewRecallActivityCell = class("NewRecallActivityCell", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function NewRecallActivityCell:create(idx)
    local ret = NewRecallActivityCell.new()
    Drequire("game.activity.NewRecall.NewRecallActivityCell_ui"):create(ret)

    return ret
end

function NewRecallActivityCell:refreshCell(info , idx)
	dump(info, "NewRecallActivityCell refreshCell ")
    self.m_info = info

    local show
    if info.allianceName and info.allianceName ~= "" then
    	show = "("..info.allianceName..") " ..info.name
    else
    	show = info.name
    end
    self.ui.m_nameLabel:setString(show)
	local pic = "g044.png"
	local head = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType_HEAD_ICON)
	CCCommonUtilsForLua:setSpriteMaxSize(head, 60, false)
	self.ui.m_iconNode:removeAllChildren()
	self.ui.m_iconNode:addChild(head)
end

function NewRecallActivityCell:onEnter()
end

function NewRecallActivityCell:onExit()
end
-------------------------------------------- NewRecallActivityCell End --------------------------------------------

return NewRecallActivityCell