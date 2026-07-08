--[[********************************************************************************************
 ***                                        COK - 回归服                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                   回归招募 普通玩家槽位奖励界面                                  *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BackServerRecruitRewardView = class("BackServerRecruitRewardView", function( )
    return PopupBaseView:create()
end)

 --[[********************************************************************************************
 * create -- 创建                                                                               *
 *                                                                                             *
 *=============================================================================================]]
 function BackServerRecruitRewardView:create(data)
    CCLoadSprite:call("loadDynamicResourceByName", "Backserver_face")
    CCLoadSprite:call("loadDynamicResourceByName", "activity_news")
    local view = BackServerRecruitRewardView.new()
	Drequire("game.activity.backserver.recruit.BackServerRecruitRewardView_ui"):create(view, 5)
	view:initView(data)
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化视图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
 function BackServerRecruitRewardView:initView(data)
	self.data = data
    self.ctl = require("game.activity.backserver.recruit.BackServerRecruitController").getInstance()
    
    local name = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.ctl.actId, "para2")
    self.ui.m_titleLabel:setString( getLang(name) )

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_closeBtn, getLang("10010047"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getRewardBtn, getLang("164205"))

    local function touchHandle (eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
	self.ui.m_touchLayer:setTouchEnabled(true)
	self.ui.m_touchLayer:setSwallowsTouches(false)

	self.curSelectTabIndex = 1
	self:refreshTabButton()
	self:refreshList()
end

 --[[********************************************************************************************
 * refreshList -- 刷新奖励列表                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitRewardView:refreshList()
	local data = self.data.tasks[self.curSelectTabIndex]
	local ds = {}
	for _, v in pairs(data) do
		table.insert(ds, v )
	end

	table.sort( ds, function(a, b)
		return (tonumber(a.id) or 0) < (tonumber(b.id) or 0)
	end)

	self.ui:setTableViewDataSource("m_list", ds)

	--需要针对当前星级的奖励进行判断，如果都领取过了，则一键领取按钮不能使用
	self.ui.m_getRewardBtn:setEnabled(false)
	for _, v in pairs(data) do
		if v.canget == "1" and v.geted == "0" then 
			self.ui.m_getRewardBtn:setEnabled(true)
			return
		end
	end
end

 --[[********************************************************************************************
 * refreshTabButton -- 刷新顶部tab按钮状态                                                        *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitRewardView:refreshTabButton()
	local sprSel = CCLoadSprite:call("loadResource", 'BTN_yeqian01.png')
    local sprNor = CCLoadSprite:call("loadResource", 'BTN_yeqian02.png')
	for index = 1, 4 do
		local sprNor = CCLoadSprite:call("loadResource", 'BTN_yeqian02.png')
		if index == self.curSelectTabIndex then 
			self.ui["m_tabBg" .. index]:setSpriteFrame(sprSel)
			self.ui["m_tabLabel" .. index]:setColor(cc.c3b(236,220,169))
		else
			self.ui["m_tabBg" .. index]:setSpriteFrame(sprNor)
			self.ui["m_tabLabel" .. index]:setColor(cc.c3b(147,147,147))
		end
		self.ui["m_tabBg" .. index]:setContentSize(cc.size(145, 50))

		self.ui["m_tabLabel" .. index]:setString(index)
	end
end

 --[[********************************************************************************************
 * getAllRewarded -- 当点击一键领取后，网络回调成功，通知调用此接口                                    *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitRewardView:getAllRewarded()
	self:refreshList()
end


function BackServerRecruitRewardView:onEnter()
    registerScriptObserver(self, self.getAllRewarded, "BACKSERVER_RECRUIT_GETREWARD_ONCE")

end

function BackServerRecruitRewardView:onExit()
    unregisterScriptObserver(self, "BACKSERVER_RECRUIT_GETREWARD_ONCE")
end

function BackServerRecruitRewardView:onTabClick1()
	self.curSelectTabIndex = 1
	self:refreshTabButton()
	self:refreshList()
end

function BackServerRecruitRewardView:onTabClick2()
	self.curSelectTabIndex = 2
	self:refreshTabButton()
	self:refreshList()
end

function BackServerRecruitRewardView:onTabClick3()
	self.curSelectTabIndex = 3
	self:refreshTabButton()
	self:refreshList()
end

function BackServerRecruitRewardView:onTabClick4()
	self.curSelectTabIndex = 4
	self:refreshTabButton()
	self:refreshList()
end

 --[[********************************************************************************************
 * onOnceGetRewardClick -- 一键领取奖励                                                          *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitRewardView:onOnceGetRewardClick()
	local data = self.data.tasks[self.curSelectTabIndex]
	local rewardids = {}
	for _, v in pairs(data) do
		if v.geted == "0" and v.canget == "1" then 
			table.insert(rewardids, v.id)
		end
	end
    self.ctl:getReward(rewardids, self.curSelectTabIndex, self.data.slotId, true)
end

 --[[********************************************************************************************
 * onReturnClick -- 返回按钮点击                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitRewardView:onReturnClick()
    self:call("closeSelf")
end

 --[[********************************************************************************************
 * onHelpClick -- 弹出帮助信息面板                                                                *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitRewardView:onHelpClick()
    local info = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.ctl.actId, "para3")  
    local params = {}
    params.title = getLang("138056")
    params.info = getLang(info)
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function BackServerRecruitRewardView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function BackServerRecruitRewardView:onTouchEnded(x, y)
	if tonumber(x) == nil then 
        return 
    end
	
	if (not isTouchInside(self.ui.m_touchLayer, x, y)) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) then
		self:call("closeSelf")
	end
end

return BackServerRecruitRewardView