FourthAnniversarySendMsgView = class("FourthAnniversarySendMsgView",function ()
	return PopupBaseView:create()
end)

FourthAnniversarySendMsgView.__index = FourthAnniversarySendMsgView

local FourthAnniversaryBlessData = require("game.activity.FourthAnniversary.FourthAnniversaryBlessData").getInstance()
function FourthAnniversarySendMsgView:create(goodsId)
	local view = FourthAnniversarySendMsgView.new()
	Drequire("game.activity.FourthAnniversary.FourthAnniversarySendMsgView_ui"):create(view)
	if view:initView(goodsId) then
		return view
	end
end

function FourthAnniversarySendMsgView:initView(goodsId)
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			return self:onTouchMoved(x,y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	self.goodsId = goodsId
	self.ui.m_nameLabel:setString(getLang("110259"))
	self.ui.m_tips1:setString(getLang("110257"))
	self.ui.m_tips2:setString(getLang("110225"))
	local timeCell = tostring(FourthAnniversaryBlessData.sharedTimeCell)
	self.ui.m_tips3:setString(getLang("110228",timeCell))
	self.ui.m_labelBtn1:setString(getLang("133163"))
	self.ui.m_labelBtn2:setString(getLang("110226"))
	self.ui.m_labelBtn11:setString(getLang("133145"))
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
 	if not playerInfo:call("isInAlliance") then
 		self.ui.m_labelBtn2:setString(getLang("110227"))
 	end
	self.lastSharedTime = 0
	self.ui.m_labelBtn2:setPositionY(0)
	self.ui.m_labelTime:setVisible(false)
	self:onRefresh()
	return true
end

function FourthAnniversarySendMsgView:onRefresh()
	local curTime = tonumber(getTimeStamp())
	self.lastSharedTime = math.floor(FourthAnniversaryBlessData.m_lastShareTime/1000)
	if curTime < self.lastSharedTime + FourthAnniversaryBlessData.sharedTimeCell * 60 then
		self.ui.m_labelBtn2:setPositionY(14)
		self.ui.m_labelTime:setVisible(true)
		self.ui.m_btn2:setEnabled(false)
	else
		self.ui.m_labelBtn2:setPositionY(0)
		self.ui.m_labelTime:setVisible(false)
		self.ui.m_btn2:setEnabled(true)
	end
end

--前往许愿池
function FourthAnniversarySendMsgView:onClickUp1( )
	
	--前往杀戮战场，活动如果开启，则打开
	SoundController:call("playEffects", Music_Sfx_click_button)
	-- CCSafeNotificationCenter:postNotification("msg.FourthAnniversaryBlessView.goToAncestral")
	-- self:closeView()
	local currentSceneId = SceneController:call("getCurrentSceneId")

    if currentSceneId ~= SCENE_ID_MAIN then
        local world = WorldMapView:call("instance")
        if world then
            world:call("leaveWorld")
        else 
            SceneController:call("gotoScene", SCENE_ID_MAIN)
        end
    else
        PopupViewController:call("removeAllPopupView")
        CCCommonUtilsForLua.jumpToTarget(1, 428000)
    end
end

--前往世界
function FourthAnniversarySendMsgView:onClickUp2()
	local index = WorldController:call("getIndexByPoint", WorldController:call("getInstance"):getProperty("selfPoint"))
	-- if SceneController:call("getInstance"):getProperty("currentSceneId") == SCENE_ID_WORLD then
	if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
		WorldMapView:call("instance"):call("gotoTilePoint", WorldController:call("getInstance"):getProperty("selfPoint"))
	else
		SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, index)
	end
	PopupViewController:call("forceClearAll", true)
end

function FourthAnniversarySendMsgView:sendToChatRoom(uid,timeStamp)
	local toolInfo = ToolController:call("getToolInfoForLua",self.goodsId)
	local toolName = toolInfo:call("getName")
	local param = {
    {
        type = 1,
        xmlId = tostring(self.goodsId),
    },
    {
    	type = 2,
       	dialog= "110246",
       	textColor = "0:0:255"
	}

	}
	
	local myUid = uid --playerInfo:getProperty("uid")
	local curTime = timeStamp --getTimeStamp()
	local msgId = myUid..";"..tostring(curTime)..";"..self.goodsId --消息的唯一id
	
	local chat = Drequire("game.controller.ChatSharedController")
	--110229=亲爱的朋友，我正在参与集画瓜分100,000,000金币活动。现在急需一张{0}，请快来协助我！
    chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE, "110229", param, "fourthAnniversaryBless",msgId)   
    self:closeView()
end

function FourthAnniversarySendMsgView:onClickDown()
	SoundController:call("playEffects", Music_Sfx_click_button)
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
 	if not playerInfo:call("isInAlliance") then
 		PopupViewController:call("removeAllPopupView")
 		LuaController:call("openJoinAllianceView")
 		return
 	end

	self.ui.m_btn2:setEnabled(false)
	local function callback(param)		
		local data = dictToLuaTable(param)
		-- dump(data,"hxq FourthAnniversarySendMsgView data is")
		local uid = data.uid
		local timeStamp = data.time
		FourthAnniversaryBlessData.m_lastShareTime = tonumber(timeStamp)
		self:sendToChatRoom(uid,timeStamp)
	end
	FourthAnniversaryBlessData:shareBlessSendCommand(tostring(self.goodsId),callback)
end

function FourthAnniversarySendMsgView:update(dt)
	local curTime = tonumber(getTimeStamp())
	local timeTemp = self.lastSharedTime + FourthAnniversaryBlessData.sharedTimeCell * 60
	if curTime < timeTemp  then
		local txt = format_time(timeTemp - curTime)
		self.ui.m_labelTime:setString(txt)
	end
	if math.abs(curTime - timeTemp) <= 1 then
		self:onRefresh()
	end
end

function FourthAnniversarySendMsgView:closeView( )
	self:call("closeSelf")
end

function FourthAnniversarySendMsgView:onEnter()
	if self.m_entryId ~= nil then self.m_entryId = nil end
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.5, false)

	local function refresh()
		self:onRefresh()
	end
	local handler = self:registerHandler(refresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg.FourthAnniversarySendMsgView.refresh")
end

function FourthAnniversarySendMsgView:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	if self.m_entryId ~= nil then
		self.m_entryId = nil
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.FourthAnniversarySendMsgView.refresh")
end

function FourthAnniversarySendMsgView:onTouchBegan(x,y)
	if isTouchInside(self.ui.m_sprBg,x,y) then
		self.onTouch = true
		-- self:closeView()
	else
		self.onTouch = false
	end
	return true
end

function FourthAnniversarySendMsgView:onTouchMoved(x,y)
	-- body
end

function FourthAnniversarySendMsgView:onTouchEnded(x,y)
	if not self.onTouch and not isTouchInside(self.ui.m_sprBg,x,y) then
		self:closeView()
	end
end

return FourthAnniversarySendMsgView