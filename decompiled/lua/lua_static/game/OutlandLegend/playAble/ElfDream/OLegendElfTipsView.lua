--月光弹窗

local OLegendElfTipsView = class("OLegendElfTipsView", PopupBaseView)

local HeadCell =  class("HeadCell", cc.Layer)

local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()

function OLegendElfTipsView:create(data)
    CCLoadSprite:call("loadDynamicResourceByName", "OLegend_MoonDream_face")
    local view = OLegendElfTipsView.new()
    Drequire("game.OutlandLegend.playAble.ElfDream.OLegendElfTipsView_ui"):create(view, 0)
	if view:initView(data) == false then
		return nil
	end
  	return view
end

local acs_tab_1 = 1
local acs_tab_2 = 2

function OLegendElfTipsView:initView(data)
    self.data = data
	self.ui.m_pLabelTittle:setString(getLang("52904007"))
    self.currentTabIndex = data.type
    self:initTabView()
    return true
end

function OLegendElfTipsView:initTabView()
    local view_1 = Drequire("game.OutlandLegend.playAble.ElfDream.OLegendElfTipsLeftView"):create(self.data)
    local view_2 = Drequire("game.OutlandLegend.playAble.ElfDream.OLegendElfTipsRightView"):create(self.data)
    self.orgLeftPosX = self.ui.m_listNode_1:getPositionX()
    self.orgRightPosX = self.ui.m_listNode_2:getPositionX()
    view_1:setPositionX(-40)
    view_2:setPositionX(-40)
    self.ui.m_listNode_1:addChild(view_1)
    self.ui.m_listNode_2:addChild(view_2)
    self:updateViewData(self.currentTabIndex)
end

function OLegendElfTipsView:updateViewData(tabIndex)
    if tabIndex == acs_tab_1 then 
        self.ui.m_btnRight:setEnabled(true)
        self.ui.m_btnLeft:setEnabled(false)
        self.ui.m_listNode_1:setVisible(true)
	    self.ui.m_listNode_2:setVisible(false)
        self.ui.m_listNode_1:setPositionX(self.orgLeftPosX)
        self.ui.m_listNode_2:setPositionX(2000)
    elseif tabIndex == acs_tab_2 then
        self.ui.m_btnRight:setEnabled(false)
        self.ui.m_btnLeft:setEnabled(true)
        self.ui.m_listNode_1:setVisible(false)
	    self.ui.m_listNode_2:setVisible(true)
        self.ui.m_listNode_2:setPositionX(self.orgRightPosX)
        self.ui.m_listNode_1:setPositionX(2000)
    end
end

function OLegendElfTipsView:onBtnLeftClick( )
    self.currentTabIndex = acs_tab_1
    self:updateViewData(self.currentTabIndex)
end

function OLegendElfTipsView:onBtnRightClick()
    self.currentTabIndex = acs_tab_2
    self:updateViewData(self.currentTabIndex)
end

function OLegendElfTipsView:onButtonClose()
	self:call("closeSelf")
end 

function OLegendElfTipsView:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end

function OLegendElfTipsView:getViewContentSize()
    return self:getContentSize()
end 

function OLegendElfTipsView:onEnter()
    
      
end 

function OLegendElfTipsView:onExit()


end 

return OLegendElfTipsView