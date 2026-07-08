-- 文明皮肤切换道具Cell
local CivilizationSkinItemCell = class("CivilizationSkinItemCell",function()
    return cc.Layer:create()
end)

CivilizationSkinItemCell.__index = CivilizationSkinItemCell

function CivilizationSkinItemCell:create(info)
    local cell  = CivilizationSkinItemCell.new()
    Drequire("game.civilization.SkinChange.CivilizationSkinItemCell_ui"):create(cell)
    if cell:initCell(info) then
        return cell
    end
end

function CivilizationSkinItemCell:initCell(info)
    self.info = info
    self.ui.m_nodeIcon:removeAllChildren()
    local node = cc.Node:create()
    self.ui.m_nodeIcon:addChild(node)
    local itemData = {}
    itemData.type = 0 --道具
    itemData.itemId = info.itemId
    itemData.num = info.num
    local itemNumLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
    self.ui.m_nodeIcon:addChild(itemNumLabel)
    itemNumLabel:setAnchorPoint(1, 0.5)
    itemNumLabel:setPosition(cc.p(40,-30))
    LibaoCommonFunc.createItemInfoShow(itemData, node, 90, nil, itemNumLabel, nil, true)

    self.ui.m_lbl1:setString(getLang(info.name))
    self.ui.m_lbl2:setString(getLang(info.desc))
    self.ui.m_lbl3:setString(info.gold or 0)
    -- self.ui.m_nodeBuy:setVisible(info.num <= 0)
    self.ui.m_btnGo:setVisible(info.num <= 0)
    self.ui.m_btnUse:setVisible(info.num > 0)
    return true
end

function CivilizationSkinItemCell:onClickBuy()
    
end

function CivilizationSkinItemCell:onClickUse()
    local function laFunc(  )
		ToolController:call("useTool", atoi(self.info.itemId), 1, true, false)
	end
	local name = getLang(self.info.name)
	YesNoDialog:call("show", getLang("104955", name), cc.CallFunc:create(laFunc))
	
end

function CivilizationSkinItemCell:onClickGo()
	local params = {}
    params.title = getLang("108730")	--108730=说明
    params.info = getLang("624831")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return CivilizationSkinItemCell