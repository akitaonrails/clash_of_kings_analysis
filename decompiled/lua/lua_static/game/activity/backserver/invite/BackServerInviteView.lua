--[[********************************************************************************************
 * regression_server.enter -- 进入回归服 网络协议                                                 *
 *                                                                                             *
 *=============================================================================================]]

 local REGRESSION_SERVER_ENTER_COMMAND = "regression_server.enter"
 local RegressionServerEnterCommand = class("RegressionServerEnterCommand", LuaCommandBase)
 
 function RegressionServerEnterCommand.create()
	GameController:call("showWaitInterface")
	local ret = RegressionServerEnterCommand.new()
	ret:initWithName(REGRESSION_SERVER_ENTER_COMMAND)
	return ret
 end
 
 function RegressionServerEnterCommand:handleReceive(dict)
	 MyPrint("RegressionServerEnterCommand handleReceive")
	 local cmdname = dict:valueForKey("cmd"):getCString()
	 if cmdname ~= REGRESSION_SERVER_ENTER_COMMAND then
		 MyPrint("RegressionServerEnterCommand cmdname is nil")
		 return false
	 end
	 local params = dict:objectForKey("params")
	 if nil == params then
		 MyPrint("RegressionServerEnterCommand params is nil")
		 return true
	 end
	 params = tolua.cast(params, "CCDictionary")
	 -- MyPrint("params", params)
	 local tbl = dictToLuaTable(params)   
	 -- dump(tbl,"RegressionServerEnterCommand tbl")
	 GameController:call("removeWaitInterface")
	 if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
		 if tbl.errorCode == "52525428" then 
			 LuaController:flyHint("", "", getLang(tbl.errorCode, tbl.cdTime))
		 else
			 LuaController:flyHint("", "", getLang(tbl.errorCode))
		 end
		 return true
	 end
	 
	--  SceneController:call("setChangeSceneType", BattleChangeType.OtherServer)
	--  GameController:call("crossServerHandler", params, true)

	local serverInfo = tbl.serverInfo
 	local ip = serverInfo.ip
 	local zone = serverInfo.zone
 	local port = tonumber(serverInfo.port) or 8088
 	local gameUid = serverInfo.uid

	--如果fb是登录状态的token 要把它清掉
	if CCCommonUtilsForLua:call("fbIsLogin") == true then
		FBUtiliesInLua:call("fbLogout")
	end

	CCUserDefault:sharedUserDefault():setStringForKey("account_ip", ip)
 	CCUserDefault:sharedUserDefault():setStringForKey("account_zone", zone)
 	CCUserDefault:sharedUserDefault():setIntegerForKey("account_port", port)
 	-- CCUserDefault:sharedUserDefault():setStringForKey("game_uid", gameUid)

	 if (CCCommonUtilsForLua:call("getIsUseDES")) then
        DESUserDefault:call("setValueForKey", "game_uid", gameUid)
	end
	cc.UserDefault:getInstance():flush()

	--弹出面板提示，要求玩家强制关闭游戏
	--369988=您即将转入回归服，请重新登录游戏
	local callfunc = cc.CallFunc:create(function ( ... )
		GameController:call("quitGame")
	end)
	local dialog = YesNoDialog:call("showYesDialog", getLang("369988"), false, callfunc, false)
    dialog:call("setCloseCallback", callfunc )

	return true
 end

--[[********************************************************************************************
 ***                                        COK - 回归服                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                    回归服 回归邀请界面                                         *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BackServerInviteView = class("BackServerInviteView", function( )
    return PopupBaseView:create()
end)

 --[[********************************************************************************************
 * create -- 创建                                                                               *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteView:create(isLoginPop)
    CCLoadSprite:call("loadDynamicResourceByName", "Backserver_face")
    local view = BackServerInviteView.new(isLoginPop)
	Drequire("game.activity.backserver.invite.BackServerInviteView_ui"):create(view, 5)
	view:initView()
	return view
end

 --[[********************************************************************************************
 * ctor -- 构造函数，保存是否为拍脸弹出的状态                                                        *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteView:ctor(isLoginPop)
	self.isLoginPop = isLoginPop
end

 --[[********************************************************************************************
 * initView -- 初始化视图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteView:initView()
	local name = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", "57703", "name")
	local para1 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", "57703", "para1")
	local para2 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", "57703", "para2")
    self.ui.m_conLabel:setString( getLang(name) )
    self.ui.m_desLabel:setString( getLang(para1) )
    CCCommonUtilsForLua:setButtonTitle( self.ui.m_okBtn, getLang(para2) ) 
    -- CCCommonUtilsForLua:setButtonTitle( self.ui.m_btn, "取消" ) 

    local hyperText = "<s 20><c 16882bff><h " .. getLang("153594") .. "@1>"
	local pLabel = IFHyperlinkText:call("create", hyperText, cc.size(300,0), true)
    pLabel:setAnchorPoint(anchor)
    pLabel:setPosition(0, -187)
    self.ui.m_rootNode:addChild(pLabel)

    local function onRegisterHyper() self:onClickCondition() end
    local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
    pLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)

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

	--根据时间判定是否显示按钮还是倒计时文本
	local openEnterTime = require("game.activity.backserver.invite.BackServerInviteController").getInstance().enterStartTime
	self.leftTime = openEnterTime - getTimeStamp()
	if self.leftTime <=0 then 
		--开启转入
		self.ui.m_timeLabel:setVisible(false)
		self.ui.m_okBtn:setVisible(true)
	else
		--未到转入开启时间
		self.ui.m_timeLabel:setVisible(true)
		self.ui.m_okBtn:setVisible(false)
		
		self.ui.m_timeLabel:setString(CC_SECTOA(self.leftTime))
		if self.entry ~= nil then 
			unscheduleLuaScriptFunc(self.entry)
		end
		self.entry = scheduleLuaScriptFunc(self, self.updateLeftTime)
	end

	--读取配置表，刷新界面中各种奖励信息的数据
	local cfg = luaXmlController:getGroupByKey('luaxml_BackServerInvite')
	local data = {}
	for _, v in pairs(cfg) do
		table.insert(data, v)
	end
	
	local function sortByOrder( a,b )
		return atoi(a.id) < atoi(b.id)
	end
	table.sort( data, sortByOrder)

	self.ui:setTableViewDataSource("m_list",data)
end

function BackServerInviteView:updateLeftTime()
	self.leftTime = self.leftTime - 1
	self.ui.m_timeLabel:setString(CC_SECTOA(self.leftTime))
	if self.leftTime ~= nil and self.leftTime <= 0 and self.entry ~= nil then 
		unscheduleLuaScriptFunc(self.entry)
		self.ui.m_timeLabel:setVisible(false)
		self.ui.m_okBtn:setVisible(true)
	end
end

 --[[********************************************************************************************
 * onClickCondition -- 点击查看飞区条件                                                           *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteView:onClickCondition()
    if isCrossServerNow() then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("115869"))
	else
		local selfServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
		Dprint("selfServerId", selfServerId)
		local param = {}
		param.confirm = true
		param.serverId = selfServerId
		param.targetServerName = ""
        param.requrl = "regression_server.conditions"
		param.transferConditionsConfig = "backserver_transfer_conditions"
		param.regressionCleanmail = "regression_server.cleanmail"
		local view = Drequire("game.CommonPopup.ChangeServer.ChangeServerConditions"):create(param)
		PopupViewController:addPopupView(view)
	end
end

 --[[********************************************************************************************
 * onOkClick -- 确认飞区                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteView:onOkClick()
	local function changeServer() self:startChangeServer() end
	local view = WarningView:call("create", getLang("105261"), getLang("364030"), cc.CallFunc:create(changeServer), getLang("105260"))
    PopupViewController:addPopupView(view)
end
function BackServerInviteView:startChangeServer()
	--飞区
	local RegressionServerEnterCmd = RegressionServerEnterCommand.create()
	RegressionServerEnterCmd:send()

	self.ui.m_okBtn:setEnabled(false)
end

 --[[********************************************************************************************
 * onNoClick -- 取消飞区                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteView:onNoClick()
    self:call("closeSelf")
end

 --[[********************************************************************************************
 * onHelpClick -- 帮助文档                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteView:onHelpClick()
	local info = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", "57703", "desc")  
    local params = {}
    params.title = getLang("138056")
    params.info = getLang(info)
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function BackServerInviteView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function BackServerInviteView:onTouchEnded(x, y)
    if tonumber(x) == nil then 
        return 
    end

	if ( (not isTouchInside(self.ui.m_touchLayer, x, y)) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		self:call("closeSelf")
	end
end

 --[[********************************************************************************************
 * clearMailsBack -- 清理邮件后，修正转服按钮状态                                                   *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteView:clearMailsBack()
	local openEnterTime = require("game.activity.backserver.invite.BackServerInviteController").getInstance().enterStartTime
	self.leftTime = openEnterTime - getTimeStamp()
	if self.leftTime <=0 then 
		self.ui.m_okBtn:setVisible(true)
		self.ui.m_okBtn:setEnabled(true)
	end
end

function BackServerInviteView:onEnter()
	registerScriptObserver(self, self.clearMailsBack, "ChangeServerConditionsClearMails")
end

function BackServerInviteView:onExit()
	if self.entry ~= nil then 
		unscheduleLuaScriptFunc(self.entry)
	end
	
	--如果此次弹窗为拍脸弹出，则发送一个消息，让icon播放一个飞入图标动画
	if self.isLoginPop then 
		CCSafeNotificationCenter:postNotification("BackServerInviteViewLoginPopClose")
	end
	unregisterScriptObserver(self, "ChangeServerConditionsClearMails")
end

return BackServerInviteView