--pve交付模块
local PVEMapBuildCtl = require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance()

local PVEBuildTradeView = class("PVEBuildTradeView", function()
    return cc.Node:create()
end)

function PVEBuildTradeView:create(params)
    local view = PVEBuildTradeView.new()
    Drequire("game.PVE2023.PVEBuild.View.PVEBuildTradeView_ui"):create(view)
    if view:initNode(params) then
        return view
    end
end

function PVEBuildTradeView:initNode(params)
    self.model = params.model
    self.parent = params.parent
    self.cityIndex = params.cityIndex
    self.ui.m_lbTili1:setString("X1")
    self.ui.m_lbTili2:setString("X1")
    local moduleConfig = self.model.moduleConfig
    self.buildModuleId = self.model.buildData.buildModuleId
    self.viewBtnNames = self.model:getViewBtnNames(self.buildModuleId)
    self.viewStateBtnNames = self.model:getViewStateBtnNames(self.buildModuleId)
    self:refreshUI()
    return true
end

function PVEBuildTradeView:refreshUI()
    if string.isNilOrEmpty(self.viewBtnNames[1]) then
        self.ui.m_nodeTili1:setVisible(false)
        self.ui.m_btnTradeGoods:setVisible(false)
        self.ui.m_nodeTili2:setPositionX(0)
        self.ui.m_btnTradeEquip:setPositionX(0)
    elseif string.isNilOrEmpty(self.viewBtnNames[2]) then
        self.ui.m_nodeTili2:setVisible(false)
        self.ui.m_btnTradeEquip:setVisible(false)
        self.ui.m_nodeTili1:setPositionX(0)
        self.ui.m_btnTradeGoods:setPositionX(0)
    end
    CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnTradeGoods"], getLang(self.viewBtnNames[1] or ""))
    CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnTradeEquip"], getLang(self.viewBtnNames[2] or ""))
	self.ui.m_lbSpe:setString(getLang("52631093"))
end

function PVEBuildTradeView:onClickTradeGoods()
	local v_sz = self.ui.m_viewLayer:getContentSize()
    local content_node = Drequire("game.PVE2023.PveBag.PveBagView"):create(v_sz)
    content_node:setSelectMode(2)
    content_node:setParentIns(self)
    self.ui.m_viewLayer:addChild(content_node)
end

function PVEBuildTradeView:onClickTradeEquip()
    local v_sz = self.ui.m_viewLayer:getContentSize()
    local content_node = Drequire("game.PveEquipment.View.PveEquipmentBagView"):create(v_sz)
    content_node:setIsBuildDeliver(true)
    content_node:setParentIns(self)
    self.ui.m_viewLayer:addChild(content_node)
end

function PVEBuildTradeView:reqPay(params, type)
    local anyPay = CCDictionary:create()
    local dict = CCDictionary:create()
    if type == 1 then
        dict:setObject(params, "itemArray")
    elseif type == 2 then
        dict:setObject(params, "equipArray")
    end
    anyPay:setObject(dict, "anyPay")
	PVEMapBuildCtl:reqPay(self.cityIndex, dict)
    gNotifierCenter:trigger("MSG_PVEBuildCommonView_closeSelf")
end

function PVEBuildTradeView:onEnter()
    gNotifierCenter:listen("MSG_PVEBuildTradeView_Deliver", self.reqPay, self)
end

function PVEBuildTradeView:onExit()
    gNotifierCenter:ignoreScope(self)
end

return PVEBuildTradeView
