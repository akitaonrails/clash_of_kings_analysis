-- 巨龙 战场mvp
local DragonBattleObMvpCmpView = class("DragonBattleObMvpCmpView",
	function()
		return PopupBaseView:create()
	end
)

local bTest = false
local reqInterval = 60

function DragonBattleObMvpCmpView:create()
	local view = DragonBattleObMvpCmpView.new()
	-- view.ctl = ctl or require("game.dragonBattle.DragonBattleOBController").getInstance()
	if view:isNewOBMvnOpen() then
		Drequire("game.dragonBattle.DragonBattleObMvpCmpView_ui"):create(view, 1)
		if view:initView() then return view end
	end
	
end

function DragonBattleObMvpCmpView:ctor()

end

function DragonBattleObMvpCmpView:initView( )
	if self:init(true, 0) == false then return false end

	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end
	
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	
	self:reqData()
	if bTest then
		self:refreshView(self:getTestData())
	end
	return true
end

function DragonBattleObMvpCmpView:getTestData()
	return {
		side1 = {
			sid = "12",
			abbrName = "name1",
			data = {
				{
					name = "left1",
					num = "100"
				},
				{
					name = "left2",
					num = "200"
				},
				{
					name = "left3",
					num = "300"
				},
				{
					name = "left4",
					num = "400"
				},
				{
					name = "left5",
					num = "500"
				},
				{
					name = "left6",
					num = "600"
				}
			}
		},
		side2 = {
			sid = 222,
			abbrName = "name22",
			data = {
				{
					name = "right1",
					num = "57"
				},
				{
					name = "right2",
					num = "144"
				},
				{
					name = "right3",
					num = "356"
				},
				{
					name = "right4",
					num = "568"
				},
				{
					name = "right5",
					num = "500"
				},
				{
					name = "right6",
					num = "111"
				}
			}
		},
	}
end

function DragonBattleObMvpCmpView:refreshView(params)
	Dprint("DragonBattleObMvpCmpView:refreshView")
	params = dictToLuaTable(params)
	if not (params and params.side1 and params.side2) then
		return
	end
	self.m_data = params
	dump(self.m_data, "DragonBattleObMvpCmpView:data", 4)
	-- CCSafeNotificationCenter:postNotification("dragon.battle.data.mvp.refresh")

	local config = CCCommonUtilsForLua:call("getPropById", "wap_ob_mvp", "k1") 
	if not config or config == "" then
		return
	end
	local titleDialogList = string.split(config, ";")
	if not titleDialogList or #titleDialogList == 0 then
		return
	end

	local function getShowName(sid, allanceName)
		return ""..allanceName.."(#"..sid..")"
	end
	self.ui.m_camp1:setString(getShowName(self.m_data.side1.sid, self.m_data.side1.abbrName))
	self.ui.m_camp2:setString(getShowName(self.m_data.side2.sid, self.m_data.side2.abbrName))

	local list = {}
	for k, v in ipairs(titleDialogList) do
		if self.m_data.side1.data[k] then
			local one = {
				title = v,
				left = {
					name = self.m_data.side1.data[k].name,
					num = self.m_data.side1.data[k].num
				},
				right = {
					name = self.m_data.side2.data[k].name,
					num = self.m_data.side2.data[k].num
				}
			}
			table.insert(list, one)
		end
	end
	
	self.ui:setTableViewDataSource("m_tableView", list)
end

function DragonBattleObMvpCmpView:onEnterFrame(dt)
	self:reqData()
end

function DragonBattleObMvpCmpView:reqData()
	local now = GlobalData:call("getTimeStamp")
	if not self.lastReqTime or (now - self.lastReqTime) >= reqInterval then
		require("game.dragonWorldCup.DragonWorldCupManager").reqObMvpCmpData()
		self.lastReqTime = now
	end
end

function DragonBattleObMvpCmpView:onEnter( )
	local function update (dt) self:onEnterFrame(dt) end
	self.m_entryId = self:getScheduler():scheduleScriptFunc(update, 1.0, false)

	local function callback1(param) self:refreshView(param) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "dragon.battle.data.mvp")

	local function callback2() self:reqData() end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "db.score.change")

	self:reqData()
end

function DragonBattleObMvpCmpView:onExit( )
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "dragon.battle.data.mvp")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "db.score.change")
end

function DragonBattleObMvpCmpView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_touchTimeS = GlobalData:call("getTimeStamp")
		self.m_touchPoint = ccp(x, y)
		return true
	end

	return false
end

function DragonBattleObMvpCmpView:onTouchEnded(x, y)
	local pass = GlobalData:call("getTimeStamp") - self.m_touchTimeS
	--if pass > 1 then return end

	local dis = ccpDistance(self.m_touchPoint, ccp(x, y))
	if pass < 1 and dis < 10 then
		PopupViewController:call("removePopupView", self)
	end
end

function DragonBattleObMvpCmpView:isNewOBMvnOpen()
	if bTest then
		return true
	end
	local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType == ServerType.SERVER_DRAGON_BATTLE or serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then
        -- local visible = CCCommonUtilsForLua:call("isFunOpenByKey", "wa_data_on")
        return CCCommonUtilsForLua:isFunOpenByKey("wr_new_ob_mvp")
    else
        return false
    end
end

return DragonBattleObMvpCmpView