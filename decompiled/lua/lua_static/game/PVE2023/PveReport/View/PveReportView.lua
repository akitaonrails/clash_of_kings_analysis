---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 战报&日志展示视图
---------------------------------------------------------------------------------------------
local PveReportView = class("PveReportView", PopupBaseView)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveReportView:ctor(logTab)
	CCLoadSprite:call("loadDynamicResourceByName", "PVE2023_face")
	CCLoadSprite:call("loadDynamicResourceByName", "PveBattleReport_face")
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS10_face")
	CCLoadSprite:call("loadDynamicResourceByName", "PVEMonsterIcon")
    CCLoadSprite:call("loadDynamicResourceByName", "PVEMonsterPic")
    utils.getExtendClass( "Template_ui" ):create(self,"PveReportView.ccbi",0,nil,true,{
        'onClickQuit','onClickClose','onReturnButtonClick'
    })
	self:initView(logTab)
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图
---------------------------------------------------------------------------------------------
function PveReportView:initView(logTab)
	self.m_pveReportMgr = PveReportMgr.getInstance()
    self.m_commond = self.m_pveReportMgr:getDailyRecordCommod()
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnQuit, getLang('52630032'))
	-- 子页的父结点
	self.m_contentNodes = {self.ui.m_content1,self.ui.m_content2}
	-- 子页实例
	self.m_contentRoots = {}
	-- 创建子页实例的类路径
	self.m_contentRootNames = self:getContentRoottNames()
	-- 获取子页创建的数据
	self.m_contentDatas = {
        handler(self,self.getBattleReportData),
		handler(self,self.getDailyRecordData),
	}
	-- 52630062=战斗报告
	-- 52630063=行动日志
	self.m_switchNames = { getLang('52630062'),getLang('52630063') }
	self.m_curIdx = logTab or 1
	self:setSwitch()
    -- self.m_commond:reqDailyRecord()
    return true
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function PveReportView:onEnter()
    self.ui.m_titleTxt:setString(getLang('52630061'))
    UIComponent:call("showPopupView", 1)
end
---------------------------------------------------------------------------------------------
-- setSwitch -- 设置tab按钮
---------------------------------------------------------------------------------------------
function PveReportView:setSwitch(  )
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = self.ui.nodeccb:getContentSize().width
		local bw = sw / #names
		
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names, initIdx = self.m_curIdx,
			size_cfg={sw,60,bw},parKey="PveReportView"},handler(self,self.toggleIdx))
        self.ui.m_switchroot:addChild(touchGroup)
		self.m_touchGroup = touchGroup
	end
end
---------------------------------------------------------------------------------------------
-- toggleIdx -- tab按钮点击回调
---------------------------------------------------------------------------------------------
function PveReportView:toggleIdx( switchIdx )
	local t_data = self.m_contentDatas[switchIdx]()
	if not t_data then
		self.m_touchGroup:highLight(self.m_curIdx or 1)
		return
	end
	self.m_curIdx = switchIdx
	for i,v in ipairs(self.m_contentNodes) do
		v:setVisible( i == switchIdx )
		local content = self.m_contentRoots[i]
		if content and content.onSwitchChanged then
			content:onSwitchChanged(i == switchIdx)
		end
	end
	local content_node = self.m_contentRoots[switchIdx]
	if not content_node then
		content_node = Drequire(self.m_contentRootNames[switchIdx]):create(t_data)
		self.m_contentRoots[switchIdx] = content_node
		content_node:setScale(1)
		self.m_contentNodes[switchIdx]:addChild(content_node)
	end
end
---------------------------------------------------------------------------------------------
-- getBattleReportData -- 获取战报数据
---------------------------------------------------------------------------------------------
function PveReportView:getBattleReportData(  )
	local v_sz = self.ui.m_content1:getContentSize()
	return {viewSize = v_sz}
end
---------------------------------------------------------------------------------------------
-- getDailyRecordData -- 获取日志数据
---------------------------------------------------------------------------------------------
function PveReportView:getDailyRecordData(  )
	local v_sz = self.ui.m_content2:getContentSize()
	return {viewSize = v_sz}
end
---------------------------------------------------------------------------------------------
-- getContentRoottNames -- 获取layer目录
---------------------------------------------------------------------------------------------
function PveReportView:getContentRoottNames(  )
	return {
		"game.PVE2023.PveReport.View.PveBattleReportLayer",
		"game.PVE2023.PveReport.View.DailyRecord.PveDailyRecordLayer",
	}
end
---------------------------------------------------------------------------------------------
-- onClickQuit -- 退出pve玩法
---------------------------------------------------------------------------------------------
function PveReportView:onClickQuit()
	local function confirm()
		GameController:call("showWaitInterface")
		PveEntranceMgr.getInstance():getEntranceCommod():reqExitPve()
		return
	end
	-- 52630066=领主大人，立即回到列王大陆吗？
	YesNoDialog:call("showYesNoFun", getLang("52630066"), cc.CallFunc:create(confirm), getLang("confirm"), nil, getLang("cancel_btn_label"))
end
---------------------------------------------------------------------------------------------
-- onClickClose -- 退出视图
---------------------------------------------------------------------------------------------
function PveReportView:onClickClose()
    PopupViewController:call("removeAllPopupView")
end
---------------------------------------------------------------------------------------------
-- onReturnButtonClick -- 左上角 返回按钮 点击响应函数    
---------------------------------------------------------------------------------------------
 function PveReportView:onReturnButtonClick( )
	PopupViewController:call("goBackPopupView")
end
return PveReportView
