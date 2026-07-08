-- @Author: yanwei
-- @Date:   2020-01-10 16:46:32
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-01-16 15:06:33
-- 名城列表界面，包含两个页签 1名城列表 2联盟奖励
local DarkCivilizationCtr = require('game.darkCivilization.DarkCivilizationCtr')
local DarkCivAllianceReward = Drequire('game.darkCivilization.DarkCivAllianceReward')
local DarkCivListView = class('DarkCivListView', PopupBaseView)

function DarkCivListView:create( tpe )
	CCLoadSprite:call("loadDynamicResourceByName", "avatar_icon")
	CCLoadSprite:call("loadDynamicResourceByName", "avatar_icon2")
	CCLoadSprite:call("loadDynamicResourceByName", "avatar_icon2_ext")
	CCLoadSprite:call("loadDynamicResourceByName", "avatar_icon2_ext3")
	local view = DarkCivListView.new()
	Drequire("game.darkCivilization.DarkCivListView_ui"):create(view, 0)
	if view:initView(tpe) then
		return view
	end
end

function DarkCivListView:initView( tpe )
    if FunOpenController:isUnlock("alliance_ruin", true) == false then
        return false
    end
	self:_registerTouchFuncs(self.ui.m_touchNode)
	self.control = DarkCivilizationCtr:getInstance()
	self.tpe = tpe --0只显示列表 1两个标签显示列表 2两个标签显示奖励界面
	self.rewardNode = nil
	self.listData = nil

	self:initTab()
	self:updateUI()

	return true
end

function DarkCivListView:_registerTouchFuncs(layer)
	--为了拦截tableview中cell的按钮事件
    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    layer:setTouchEnabled(true)
    layer:setSwallowsTouches(true)
    layer:registerScriptTouchHandler(onTouch)
end

function DarkCivListView:initTab(  )
	if self.tpe == 0 then
		self.ui.m_nodeTab:setVisible(false)
		self.tabIndex = 1
		local vSize = self.ui.TableViewList:getViewSize()
		self.ui.TableViewList:setViewSize(cc.size(vSize.width, vSize.height+60))
	elseif self.tpe == 1 then
		self.ui.m_nodeTab:setVisible(true)
		self.tabIndex = 1
	elseif self.tpe == 2 then
		self.ui.m_nodeTab:setVisible(true)
		self.tabIndex = 2
	end
end

function DarkCivListView:updateTab(  )
	if self.tabIndex == 1 then
		self.ui.m_btnList:setEnabled(false)
		self.ui.m_btnReward:setEnabled(true)
	else
		self.ui.m_btnList:setEnabled(true)
		self.ui.m_btnReward:setEnabled(false)
	end
end

function DarkCivListView:updateUI(  )
	self:updateTab()
	if self.tabIndex == 1 then
		self.ui.m_nodeList:setVisible(true)
		if self.listData == nil then
			self.control:reqListInfo()
		end
		if self.rewardNode then
			self.rewardNode:setVisible(false)
		end
	else
		self.ui.m_nodeList:setVisible(false)
		if self.rewardNode == nil then
			self.rewardNode = DarkCivAllianceReward:create()
			self.ui.m_content:addChild(self.rewardNode)
		else
			self.rewardNode:setVisible(true)
		end
	end
end

function DarkCivListView:onClickList(  )
	self.tabIndex = 1
	self:updateUI()
end

function DarkCivListView:onClickReward( ... )
	self.tabIndex = 2
	self:updateUI()
end

function DarkCivListView:refreshData(  )
	local cityListInfo = self.control.cityListInfo or {}
	local list = cityListInfo.list or {}
	self.ui:setTableViewDataSource('TableViewList', list)
end

function DarkCivListView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function DarkCivListView:onTouchMoved(x, y)

end

function DarkCivListView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        PopupViewController:call("getInstance"):call("goBackPopupView")
    end
end

function DarkCivListView:onEnter(  )
	registerScriptObserver(self, self.refreshData, MSG_DARKCIV_GET_LISTINFO)
end

function DarkCivListView:onExit(  )
	unregisterScriptObserver(self, MSG_DARKCIV_GET_LISTINFO)
end

return DarkCivListView