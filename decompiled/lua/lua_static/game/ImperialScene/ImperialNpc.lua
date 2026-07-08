
require "game.CommonPopup.LuaNpcTalkView"

-- npc操作宝箱时距离宝箱的距离
local NpcRwdDis = 15

ImperialNpcBase = class("ImperialNpcBase", function()
	return cc.Node:create()
end)
ImperialHeadNpc = class("ImperialHeadNpc", ImperialNpcBase)
ImperialWorkerNpc = class("ImperialWorkerNpc", ImperialNpcBase)
ImperialCitizenNpc = class("ImperialCitizenNpc", ImperialNpcBase)
ImperialRwdBox = class("ImperialRwdBox", function (  )
	return cc.Node:create()
end)

NpcState = 
{
	Free = 1,
	Thinking = 2,
	Listen = 3,
	Working = 4,
}

-- npc类型
NpcType =
{
	Worker = 1,  -- 工人
	Citizen = 2, -- 市民
	Head = 3, -- 头领
}


NpcPoint = class("NpcPoint")

function NpcPoint:ctor(pos, linkPoint)
	self.pos = pos
	self.linkPoint = linkPoint
end

ImperialPointTable = 
{
	[1] = NpcPoint.new(cc.p(-1903.8, 1886.9), {2, 18, 12}),
	[2] = NpcPoint.new(cc.p(-1609.5, 1731.6), {1, 3, 5, 7}),
	[3] = NpcPoint.new(cc.p(-1314.7, 1878.6), {2, 6}),
	[4] = NpcPoint.new(cc.p(-2035.4, 1661.0), {5, 18, 9}),
	[5] = NpcPoint.new(cc.p(-1894.3, 1588.8), {2, 4, 14, 16}),
	[6] = NpcPoint.new(cc.p(-1001.8, 1719.5), {3, 7, 8}),
	[7] = NpcPoint.new(cc.p(-1287.5, 1569.7), {2, 6, 14}),
	[8] = NpcPoint.new(cc.p(-750.7, 1597.5), {6, 17}),
	[10] = NpcPoint.new(cc.p(-1310.1, 1288.5), {11, 14}),
	[11] = NpcPoint.new(cc.p(-1575.8, 1155.5), {10, 13}),
	[13] = NpcPoint.new(cc.p(-1409.8, 1070.0), {11}),
	[14] = NpcPoint.new(cc.p(-1585.2, 1426.2), {5, 7, 10, 15}),
	[15] = NpcPoint.new(cc.p(-1800.9, 1327.9), {14}),
	[16] = NpcPoint.new(cc.p(-2037.2, 1507.7), {5, 9}),
	[17] = NpcPoint.new(cc.p(-562.7, 1504.7), {8}),
	[18] = NpcPoint.new(cc.p(-2159.2, 1737.6), {1, 4}),
	[9] = NpcPoint.new(cc.p(-2172.2, 1590.9), {4, 16}),
	[12] = NpcPoint.new(cc.p(-2056.1, 1967.4), {1}),
}

ImperialLines = 
{
	{1, 2},
	{1, 18},
	{1, 12},
	{2, 3},
	{2, 5},
	{2, 7},
	{3, 6},
	{4, 5},
	{4, 18},
	{4, 9},
	{5, 14},
	{5, 16},
	{6, 7},
	{6, 8},
	{7, 14},
	{8, 17},
	{10, 11},
	{10, 14},
	{11, 13},
	{14, 15},
	{16, 9},
}

RighteImperialPointTable = 
{
	[1] = NpcPoint.new(cc.p(3010.2, 373.2), {8, 14, 23}),
	[2] = NpcPoint.new(cc.p(2240.0, 663.7), {7, 9}),
	[3] = NpcPoint.new(cc.p(2619.4, 1120.2), {4, 10}),
	[4] = NpcPoint.new(cc.p(2516.5, 956.3), {3, 6}),
	[5] = NpcPoint.new(cc.p(1979.6, 811.6), {7}),
	[6] = NpcPoint.new(cc.p(2310.7, 827.7), {4, 7}),
	[7] = NpcPoint.new(cc.p(2111.4, 737.6), {2, 5, 6}),
	[8] = NpcPoint.new(cc.p(2816.6, 490.6), {1, 9}),
	[9] = NpcPoint.new(cc.p(2514.4, 439.7), {2, 8, 13, 14}),
	[10] = NpcPoint.new(cc.p(2821.9, 994.8), {3, 12, 27}),
	[11] = NpcPoint.new(cc.p(3506.7, 1252.0), {18}),
	[12] = NpcPoint.new(cc.p(2940.9, 933.8), {10, 19}),
	[13] = NpcPoint.new(cc.p(2289.2, 323.4), {8, 15}),
	[14] = NpcPoint.new(cc.p(3206.2, 230.5), {1, 22}),
	[15] = NpcPoint.new(cc.p(2477.1, 252.8), {13}),
	[16] = NpcPoint.new(cc.p(2559.3, -53.4), {17, 22}),
	[17] = NpcPoint.new(cc.p(2224.9, 98.4), {16, 26}),
	[18] = NpcPoint.new(cc.p(3326.7, 1155.6), {11, 21}),
	[19] = NpcPoint.new(cc.p(3080.9, 987.0), {12, 20, 27}),
	[20] = NpcPoint.new(cc.p(3202.0, 887.2), {19, 21}),
	[21] = NpcPoint.new(cc.p(3506.7, 1014.1), {18, 20}),
	[22] = NpcPoint.new(cc.p(3031.6, 127.8), {14, 16}),
	[23] = NpcPoint.new(cc.p(3365.0, 535.8), {1, 24, 25}),
	[24] = NpcPoint.new(cc.p(3509.4, 650.3), {23}),
	[25] = NpcPoint.new(cc.p(3213.3, 665.2), {23}),
	[26] = NpcPoint.new(cc.p(2075.6, 175.5), {17}),
	[27] = NpcPoint.new(cc.p(2956.5, 1074.1), {10, 19}),
}


-- 建筑的pos 对应的围城的边 和 位置 
FunBuildLocation = 
{
	-- [60] = {sides = {2,3}, pos = {-725, 1250}}
}

KaiChengNpcData = class("KaiChengNpcData")

-- function KaiChengNpcData:ctor( pos, direction, key, framecnt )
-- 	self.pos = pos
-- 	self.direction = direction
-- 	self.key = key
-- 	self.framecnt = framecnt
-- end

-- local KaiChengNpcDatas =
-- {
-- 	{cc.p(1000, 1000), 1, "huanhu", 8},

-- }




------------------------------------------------------------------------------------
----------------------GetNpcRwdCmd---------------------------------------------------
------------------------------------------------------------------------------------

-- 请求奖励信息
local GetNpcRwdCmd = class("GetNpcRwdCmd", LuaCommandBase)

function GetNpcRwdCmd.create(  )
	MyPrint("GetNpcRwdCmd.create")
	local ret = GetNpcRwdCmd.new()
	ret:initWithName("branchcity.enter")
	return ret
end

function GetNpcRwdCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "branchcity.enter" then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("GetNpcRwdCmd:handleReceive ... errorCode .. " .. errorCode)
		return true
	end

	NpcController.getInstance():onGetNewRwdData(params)
	return true
end

------------------------------------------------------------------------------------
------------------------------------------------------------------------------------
------------------------------------------------------------------------------------







------------------------------------------------------------------------------------
-------------------------OpenRwdCmd--------------------------------------------------
------------------------------------------------------------------------------------

-- 领取奖励
local OpenRwdCmd = class("OpenRwdCmd", LuaCommandBase)

function OpenRwdCmd.create( id )
	local ret = OpenRwdCmd.new()
	ret:initWithName("branchcity.takereward")
	ret:putParam("id", CCInteger:create(id))
	return ret
end

function OpenRwdCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "branchcity.takereward" then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("OpenRwdCmd:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end

	NpcController.getInstance():onReceiveRwd(params)

	return true
end

------------------------------------------------------------------------------------
------------------------------------------------------------------------------------
------------------------------------------------------------------------------------










------------------------------------------------------------------------------------
----------------------NpcController------------------------------------------------
------------------------------------------------------------------------------------

NpcController = class("NpcController")

local npccinstance = nil

function NpcController.getInstance(  )
	-- MyPrint("NpcController.getInstance")
	if nil == npccinstance then
		MyPrint("npccinstance == nil")
		npccinstance = NpcController.new()
	end
	return npccinstance
end

function NpcController.purge(  )
	npccinstance = nil
end

function NpcController:onDataInitEnd(  )
	self:getNpcRwd()
end

function NpcController:getNpcRwd( )
	require "game.ImperialScene.ImperialSceneLuaManager"
	if ImperialSceneLuaManager.getInstance():isLeftSceneOpened() == false then
		MyPrint("isLeftSceneOpened == false")
		return
	end
	local cmd = GetNpcRwdCmd.create()
	cmd:send()
end

function NpcController:receiveRwd( rwdIdx )
	if nil == self.rwds or nil == rwdIdx then
		return false
	end

	if nil == self.rwds[rwdIdx] then
		return false
	end

	if nil == self.rwds[rwdIdx].id then
		return false
	end

	local cmd = OpenRwdCmd.create(tonumber(self.rwds[rwdIdx].id))
	cmd:send()
	return true
end

function NpcController:onReceiveRwd( dict )
	local ttt = dictToLuaTable(dict)
	
	local id = dict:valueForKey("id"):intValue()
	local rmvIdx = 0
	for k,v in pairs(self.rwds) do
		MyPrint("self.rwds idx ", k)
		if v ~= nil and tonumber(v.id) == id then
			self.rwds[k] = nil
			rmvIdx = k
		end
	end
	CCSafeNotificationCenter:call("postNotification", "remove_baoxiang_by_index", CCInteger:create(rmvIdx))

	local arr = dict:objectForKey("rewardarray")
	PortActController:call("flyReward", arr, true)
	local rwdInfo = RewardController:call("retReward", arr)
	CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)

end

function NpcController:ctor(  )
	self.rwds = {}
end

function NpcController:onGetNewRwdData( dict )	
	dict = dictToLuaTable(dict)
	self.rwds = dict["rewardarray"]
	CCSafeNotificationCenter:call("postNotification", "baoxiang_data_refresh")
end

function NpcController:initNpcDyResource(  )
	local key = isIOS() and "md5" or "androidmd5"
	local CitizenMd5 = CCCommonUtilsForLua:call("getPropByIdGroup", "subcity_npc", "181002", key)
	local WorkerMd5 = CCCommonUtilsForLua:call("getPropByIdGroup", "subcity_npc", "181001", key)
	local HeadMd5 = CCCommonUtilsForLua:call("getPropByIdGroup", "subcity_npc", "181000", key)
	DynamicResourceController2:call("initAvatarResource", "Npc_Citizen_face", CitizenMd5)
	DynamicResourceController2:call("initAvatarResource", "Npc_Worker_face", WorkerMd5)
	DynamicResourceController2:call("initAvatarResource", "Npc_Head_face", HeadMd5)
end

function NpcController:getCachedNpcFrames( npctypename, direction, key, framecnt, firstframerepeatcnt )
	-- 最后一个参数表示重复第一帧的次数
	-- MyPrint("NpcController:getCachedNpcFrames")
	-- MyPrint(npctypename, direction, key, framecnt, firstframerepeatcnt)
	self.cachedFrames = self.cachedFrames or {}
	self.cachedFrames[npctypename] = self.cachedFrames[npctypename] or {}
	self.cachedFrames[npctypename][direction] = self.cachedFrames[npctypename][direction] or {}
	if nil == self.cachedFrames[npctypename][direction][key] then
		-- MyPrint("nil == self.cachedFrames[npctypename][direction][key]")
		self.cachedFrames[npctypename][direction][key] = {}
		local frames = self.cachedFrames[npctypename][direction][key]
		local head = tostring(npctypename) .. "_" .. tostring(key) .. "_" .. tostring(direction) .. "_"
		for i=0,framecnt - 1 do
			-- MyPrint("framename::::" .. head .. tostring(i) .. ".png")
			local frame = CCLoadSprite:call("loadResource", head .. tostring(i) .. ".png")
			frames[#frames + 1] = frame
		end
		if firstframerepeatcnt and firstframerepeatcnt > 0 and #frames > 0 then
			local firstframe = frames[1]
			for i=1,firstframerepeatcnt do
				frames[#frames + 1] = firstframe
			end
		end
	end
	return self.cachedFrames[npctypename][direction][key]
end

------------------------------------------------------------------------------------
------------------------------------------------------------------------------------
------------------------------------------------------------------------------------










------------------------------------------------------------------------------------
------------------------ImperialNpcBase----------------------------------------------
------------------------------------------------------------------------------------

function ImperialNpcBase:ctor()
	--MyPrint("ImperialNpcBase:ctor")

	-- MyPrint(self)

	local node = tolua.cast(self, "cc.Node")
	--MyPrint(node)

	local t = self:getPointTable()
	-- 有可能出生在任意地点
	local index = math.random(1, #t)
	self.startPtIdx = index
	--MyPrint("self.startPtIdx", self.startPtIdx)
	local spt = t[index]
	--dump(spt)
	self.endPtIdx = spt.linkPoint[math.random(1, #spt.linkPoint)]
	--MyPrint("self.endPtIdx", self.endPtIdx)
	--dump(t[self.endPtIdx])
	--MyPrint("self.startPtIdx", self.startPtIdx)
	--dump(t[self.startPtIdx])
	local subDis = cc.pSub(t[self.endPtIdx].pos, t[self.startPtIdx].pos)
	--dump(subDis)
	local random = math.random(1, 99) / 100
	--MyPrint("random", random)
	local curPos = cc.pAdd(t[self.startPtIdx].pos, cc.pMul(subDis, random))
	--MyPrint("curPos", curPos.x, curPos.y)
	node:setPosition(curPos)

	self.bg = CCLoadSprite:call("createSprite", "imp_shadow.png")
	self.bg:setScale(0.3)
	self.bg:setOpacity(125)
	self.bg:setPositionY(-15)
	self:addChild(self.bg)

	self.body = CCLoadSprite:call("createSprite", "Friend_apply_icon.png")
	--MyPrint("self.body", self.body)
	self:addChild(self.body)

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self.touchLayer = cc.Layer:create()
	self.touchLayer:setTouchEnabled(true)
	local tsize = cc.size(50, 50)
	self.touchLayer:setContentSize(tsize)
	self.touchLayer:setAnchorPoint(cc.p(0, 0))
	self.touchLayer:setPosition(cc.p(-tsize.width * 0.5, -tsize.height * 0.5))
	self:addChild(self.touchLayer)
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setSwallowsTouches(true)

	-- 初始化就是free
	self:setFree()
end

function ImperialNpcBase:update(  )
	if self and not tolua.isnull(self) and tolua.type(self) == "cc.Node" then
		local zOrder = (ImperialData.TopSceneHeight - self:getPositionY() / 2) / 2

		self:setLocalZOrder(zOrder)
	end
end

function ImperialNpcBase:onEnterFrame(  )
	if self.state == NpcState.Thinking or self.state == NpcState.Listen then
		local t = math.random(1, 5)
		if t == 1 then
			self:setFree()
		end
		return 
	end

	if self.state == NpcState.Free then
		-- 有一定概率变成思考者
		local t = math.random(1, 20)
		if t == 8 then
			self:setThinking()
		end
		return 
	end
end

function ImperialNpcBase:onEnter(  )
	local function onGetAllSetListen( ref )
		if self.state == NpcState.Free then
			self:setListen()
		end
	end
	local handler = self:registerHandler(onGetAllSetListen)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "all_set_listen")

	self:update()
	self:onEnterFrame()
	self:scheduleUpdateWithPriorityLua(function ( dt )
		if not tolua.isnull(self) then
			self:update()
		end
	end, 0)
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function ( dt )
		if not tolua.isnull(self) then
			self:onEnterFrame()
		end
	end, 1.0, false))
end

function ImperialNpcBase:onExit(  )
	self:unscheduleUpdate()
	self:getScheduler():unscheduleScriptEntry(self.entry)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "all_set_listen")
end

function ImperialNpcBase:onCleanup()
	self:unscheduleUpdate()
end

function ImperialNpcBase:getPointTable(  )
	return ImperialPointTable
end

-- 自由行动
function ImperialNpcBase:setFree( )
	-- MyPrint("ImperialNpcBase:setFree")
	self.state = NpcState.Free
	self:goMoving()
end

-- 思考
function ImperialNpcBase:setThinking(  )
	-- MyPrint("ImperialNpcBase:setThinking")
	self.state = NpcState.Thinking
	self:goMoving()
end

function ImperialNpcBase:setListen(  )
	-- MyPrint("ImperialNpcBase:setListen")
	self.state = NpcState.Listen
	self:goMoving()
end

-- 根据当前状态确定下一个要行走的点
-- 自由行走时是随机出来的 
function ImperialNpcBase:fixStartEndPtIdx(  )
	-- MyPrint("ImperialNpcBase:fixStartEndPtIdx")
	self.startPtIdx = self.endPtIdx
	local t = self:getPointTable()
	local spt = t[self.startPtIdx]
	self.endPtIdx = spt.linkPoint[math.random(1, #spt.linkPoint)]
	-- MyPrint("ImperialNpcBase self.startPtIdx .. " .. tostring(self.startPtIdx))
	-- MyPrint("ImperialNpcBase self.endPtIdx .. " .. tostring(self.endPtIdx))
end

function ImperialNpcBase:loopfun(  )
	-- MyPrint("loopfun")
	self:stopAllActions()
	local predir = self:getCurrentDirection()
	self:fixStartEndPtIdx()
	local nowdir = self:getCurrentDirection()
	if predir ~= nowdir then
		self:goMoving()
	else
		-- 不需要重新设置自身动画动画
		self:moveSelf()
	end
end

function ImperialNpcBase:goMoving(  )
	-- MyPrint("ImperialNpcBase:goMoving")
	-- 先停止所有动作
	self:stopAllActions()
	if self.state == NpcState.Thinking or self.state == NpcState.Listen then
		
	else 
		self:moveSelf()
	end

	self:fixBodyCartoon()
end

function ImperialNpcBase:moveSelf(  )
	local targetPt = self:getTargetPosition()
	local callfun = self:getTargetCallfun()
	local speed = self:getSpeed()
	-- MyPrint("targetPt")
	-- dump(targetPt)
	-- MyPrint("speed", speed)
	local nowpos = cc.p(self:getPositionX(), self:getPositionY())
	-- MyPrint("self:getPosition", nowpos.x, nowpos.y)
	local subDis = cc.pGetDistance(targetPt, nowpos)
	-- MyPrint("subDis", subDis)
	local time1 = subDis / speed
	-- MyPrint("time1", time1)
	local mv = cc.MoveTo:create(time1, targetPt)
	-- MyPrint(mv)
	self:runAction(cc.Sequence:create(mv, callfun))
end

function ImperialNpcBase:fixBodyCartoon(  )
	-- MyPrint("ImperialNpcBase:fixBodyCartoon")
	local frames = self:getCurFrames()
	-- dump(frames, "frames")
	local dt = self:getCurFrameDt()
	self.body:stopAllActions()
	if nil == frames or #frames == 0 then
		self.body:setVisible(false)
	else
		self.body:setVisible(true)
		self.body:setSpriteFrame(frames[1])

		local animation = cc.Animation:createWithSpriteFrames(frames, dt)
		local animate = cc.Animate:create(animation)
		self.body:runAction(cc.RepeatForever:create(animate))
	end
end

function ImperialNpcBase:getCurFrameDt(  )
	return 1.0 / 8
end

-- 1 左下  2 左上  3 右上  4 右下
function ImperialNpcBase:getCurrentDirection(  )
	-- MyPrint("ImperialNpcBase:getCurrentDirection")
	-- 默认采用 endpt 和 startpt的相对位置加以确定
	local t = self:getPointTable()
	local startpos = t[self.startPtIdx].pos
	local endpos = t[self.endPtIdx].pos

	return self:getDirectionBySpEp(startpos, endpos)

end

function ImperialNpcBase:getDirectionBySpEp( startpos, endpos )
	local ret = 1
	if startpos.x > endpos.x then
		if startpos.y > endpos.y then
			ret = 1
		elseif startpos.y < endpos.y then
			ret = 2
		end
	elseif startpos.x < endpos.x then
		if startpos.y < endpos.y then
			ret = 3
		elseif startpos.y > endpos.y then
			ret = 4
		end
	end
	return ret
end

function ImperialNpcBase:getTargetCallfun(  )
	local function _callBack()
		self:loopfun()
	end
	return cc.CallFunc:create(_callBack)
end

function ImperialNpcBase:getTargetPosition(  )
	-- MyPrint("ImperialNpcBase:getTargetPosition")
	local t = self:getPointTable()
	return t[self.endPtIdx].pos
end

function ImperialNpcBase:onTouchBegan( x, y )
	if isTouchInside(self.touchLayer, x, y) then
		self.startTouchPt = cc.p(x, y)
		return true
	end
	return false
end

function ImperialNpcBase:onTouchEnded( x, y )
	if x and y and isTouchInside(self.touchLayer, x, y) and cc.pGetDistance(cc.p(x, y), self.startTouchPt) < 10 then
		MyPrint("aaaa i am touched")
		CCSafeNotificationCenter:postNotification("all_set_listen")
		self:showTouchPop()				
	end
end

------------------------------------------------------------------------------------
------------------------------------------------------------------------------------
------------------------------------------------------------------------------------









------------------------------------------------------------------------------------
----------------------------cityzen------------------------------------
------------------------------------------------------------------------------------

local GoRwdStage = 
{
	StageRun = 1,
	StageOpen = 2,
}

function ImperialCitizenNpc:ctor( )
	self.super.ctor(self)

	-- 去打开宝箱时 存储的相关数据
	self.goRwdData = {}
	self.curRouteIdx = 0
	self.scene_focus = false
end

function ImperialCitizenNpc:showBubble(  )
	local node = cc.Node:create()
	local btn = CCLoadSprite:call("createSprite", "army_icon_bg.png")
	btn:setAnchorPoint(cc.p(0.5, 0))
	btn:setPositionY(20)
	node:addChild(btn)

	local baoxiang = CCLoadSprite:call("createSprite", "icon_binding_FB.png")
	baoxiang:setAnchorPoint(cc.p(0.5, 0.5))
	CCCommonUtilsForLua:call("setSpriteMaxSize", baoxiang, 40, true)
	baoxiang:setPosition(cc.p(btn:getContentSize().width * btn:getScaleX() * 0.5, btn:getContentSize().height * btn:getScaleY() * 0.5))
	btn:addChild(baoxiang)
	self:addChild(node)
	node:setTag(123123)
	btn:setScale(0.7)


end

function ImperialCitizenNpc:hideBubble(  )
	self:removeChildByTag(123123)
end

-- 开启宝箱
function ImperialCitizenNpc:openRwd(  )
	self:stopAllActions()
	local delay = cc.DelayTime:create(1)
	local function callreceiveRwd(  )
		NpcController.getInstance():receiveRwd(self.goRwdData.index)
		self.scene_focus = false
		self:hideBubble()
	end
	local callfun1 = cc.CallFunc:create(callreceiveRwd)
	local function _callBack()
		self:setFree()
	end
	local callfun2 = cc.CallFunc:create(_callBack)
	self:runAction(cc.Sequence:create(delay, callfun1, callfun2))
	self.goRwdData.stage = GoRwdStage.StageOpen
	self:fixBodyCartoon()
end

function ImperialCitizenNpc:getSpeed(  )
	if self.state == NpcState.Working 
		and self.goRwdData.stage == GoRwdStage.StageRun
		then
		return 60
	end
	return 30
end

function ImperialCitizenNpc:getTargetCallfun(  )
	local callfun = self.super.getTargetCallfun(self)
	if self.state == NpcState.Working 
		and self.curRouteIdx > #self.goRwdData.route 
		then
		-- 如果要最后走到要打开宝箱的位置
		local function _callBack()
			self:openRwd()
		end
		callfun = cc.CallFunc:create(_callBack)
	end
	return callfun
end

function ImperialCitizenNpc:getTargetPosition(  )
	-- MyPrint("ImperialCitizenNpc:getTargetPosition")
	local targetPt = self.super.getTargetPosition(self)
	local nowpos = cc.p(self:getPositionX(), self:getPositionY())
	if self.state == NpcState.Working 
		and self.curRouteIdx > #self.goRwdData.route 
		then
		-- 如果要最后走到要打开宝箱的位置
		targetPt = self.goRwdData.endPt
		local nowDis = cc.pGetDistance(nowpos, targetPt)
		local interval = NpcRwdDis
		if interval > nowDis then
			interval = nowDis
		end
		local percent = interval / nowDis
		targetPt = cc.pAdd(nowpos, cc.pMul(cc.pSub(targetPt, nowpos), 1 - percent))
	end
	return targetPt
end

function ImperialCitizenNpc:getRandomDialogId(  )
	local dialogs = CCCommonUtilsForLua:call("getPropById", "181002", "dialog")
	local t = string.split(dialogs, ";")
	if t == nil or #t <= 0 then
		return ""
	end
	local idx = math.random(1, #t)
	return t[idx]
end

function ImperialCitizenNpc:showTouchPop(  )
	local nt = LuaNpcTalkType.Citizen
	local dialog = self:getRandomDialogId()
	dialog = getLang(dialog)


	-- if true then
	-- 	CCCommonUtilsForLua:call("flyText", dialog)
	-- 	return
	-- end

	
	local dialogs = {dialog}
	local view = LuaNpcTalkView.create(dialogs, nt)
	if view ~= nil then
		PopupViewController:call("addPopupView", view)
	end
end

-- 根据当前状态确定下一个要行走的点
-- 自由行走时是随机出来的 
function ImperialCitizenNpc:fixStartEndPtIdx(  )
	-- MyPrint("ImperialCitizenNpc:fixStartEndPtIdx")
	-- MyPrint("self.endPtIdx .. ", self.endPtIdx)
	-- MyPrint("self.startPtIdx .. ",  self.startPtIdx)
	-- MyPrint("self.state", self.state)
	local t = self:getPointTable()
	local nowpos = cc.p(self:getPositionX(), self:getPositionY())
	if self.state == NpcState.Working then
		local preEndPtIdx = self.endPtIdx
		self.curRouteIdx = self.curRouteIdx + 1
		-- MyPrint("self.curRouteIdx", self.curRouteIdx)
		if self.curRouteIdx <= #self.goRwdData.route then
			self.endPtIdx = self.goRwdData.route[self.curRouteIdx]
			if self.curRouteIdx > 1 then
				self.startPtIdx = preEndPtIdx
			else
				if self.startPtIdx == self.endPtIdx then
					self.startPtIdx = preEndPtIdx
				end
			end
		else
			if #self.goRwdData.route > 0 then
				-- 找到宝箱所在的line 将另一端点当作endPtIdx
				local line = self.goRwdData.line
				if line[1] == self.endPtIdx then
					self.endPtIdx = line[2]
				else
					self.endPtIdx = line[1]
				end
				self.startPtIdx = preEndPtIdx
			else
				if cc.pGetDistance(nowpos, t[self.startPtIdx].pos) > cc.pGetDistance(self.goRwdData.endPt, t[self.startPtIdx].pos) then
					-- 此时需要调头
					self.endPtIdx = self.startPtIdx
					self.startPtIdx = preEndPtIdx
				end
			end
		end
	else
		self.startPtIdx = self.endPtIdx
		local spt = t[self.startPtIdx]
		self.endPtIdx = spt.linkPoint[math.random(1, #spt.linkPoint)]
	end

	-- MyPrint("ImperialCitizenNpc self.startPtIdx .. " .. tostring(self.startPtIdx))
	-- MyPrint("ImperialCitizenNpc self.endPtIdx .. " .. tostring(self.endPtIdx))
end

function ImperialCitizenNpc:setGoToGetRwd( goRwdData )
	self.goRwdData = goRwdData
	self.curRouteIdx = 0
	self.state = NpcState.Working
	self.goRwdData.stage = GoRwdStage.StageRun
	self.scene_focus = true
	self:showBubble()
	self:fixStartEndPtIdx()
	self:goMoving()
end

function ImperialCitizenNpc:getCurFrames(  )
	local direction = self:getCurrentDirection()
	local cnt = 1
	local key
	local firstframerepeatcnt = 0
	if self.state == NpcState.Listen then
		key = "stand"
		cnt = 1
	elseif self.state == NpcState.Thinking then
		key = "stand"
		cnt = 9
		firstframerepeatcnt = 9
	elseif self.state == NpcState.Free then
		key = "walk"
		cnt = 8
	elseif self.state == NpcState.Working then
		if self.goRwdData.stage == GoRwdStage.StageRun then
			key = "run"
			cnt = 8
		else
			key = "stand"
			cnt = 1
		end
	end
	return NpcController.getInstance():getCachedNpcFrames("pingmin", direction, key, cnt, firstframerepeatcnt)
end

function ImperialCitizenNpc:getCurFrameDt( )
	if self.state == NpcState.Working 
		and self.goRwdData.stage == GoRwdStage.StageRun
		then
		return 1.0 / 16
	end
	return 1.0 / 8
end

function ImperialCitizenNpc:update(  )
	ImperialNpcBase.update(self)

	if nil ~= self.scene_focus and self.scene_focus == true then
		local scene = ImperialScene:call("getInstance")
		if nil ~= scene then
			local posx = self:getPositionX()
			local posy = self:getPositionY()
			local scale = 2
			if CCCommonUtilsForLua:call("isIosAndroidPad") == false then
				scale = 1
			end
			scene:call("onMoveToPos", posx, posy, 2, 0, scale, true)
		end
	end
end

function ImperialCitizenNpc:onEnter(  )
	ImperialNpcBase.onEnter(self)

	local function onGetSceneTouched( ref )
		self.scene_focus = false
	end
	local handler = self:registerHandler(onGetSceneTouched)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "SCENE_TOUCHES_BEGAN")

end

function ImperialCitizenNpc:onExit(  )
	ImperialNpcBase.onExit(self)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "SCENE_TOUCHES_BEGAN")
end
------------------------------------------------------------------------------------
------------------------------------------------------------------------------------
------------------------------------------------------------------------------------









------------------------------------------------------------------------------------
---------------------------worker---------------------------------------------
------------------------------------------------------------------------------------

local HelpBuildStage = 
{
	StageWalk = 1,
	StageBuild = 2,
}

function ImperialWorkerNpc:ctor(  )
	self.super.ctor(self)
	self.curRouteIdx = 0
	-- 协助建造建筑时用到的变量
	self.helpBuildData = {}

	self.bg:setPositionY(-10)
end

-- worker施工
function ImperialWorkerNpc:startWorking(  )
	self:stopAllActions()
	self.helpBuildData.state = HelpBuildStage.StageBuild
	self:fixBodyCartoon()
end

function ImperialWorkerNpc:getSpeed(  )
	return 30
end

function ImperialWorkerNpc:getTargetCallfun(  )
	local callfun = self.super.getTargetCallfun(self)
	if self.state == NpcState.Working
		and self.curRouteIdx > #self.helpBuildData.route
		then
		-- 走到终点 然后进行施工
		local function _callBack()
			self:startWorking()
		end
		callfun = cc.CallFunc:create(_callBack)
	end
	return callfun
end

function ImperialWorkerNpc:getTargetPosition(  )
	-- MyPrint("ImperialWorkerNpc:getTargetPosition")
	local targetPt = self.super.getTargetPosition(self)
	if self.state == NpcState.Working
		and self.curRouteIdx > #self.helpBuildData.route
		then
		-- 走到终点 然后进行施工
		targetPt = self.helpBuildData.endPt
	end
	return targetPt
end

function ImperialWorkerNpc:getRandomDialogId(  )
	-- return "1"
	local dialogs = CCCommonUtilsForLua:call("getPropById", "181001", "dialog")
	local t = string.split(dialogs, ";")
	if t == nil or #t <= 0 then
		return ""
	end
	local idx = math.random(1, #t)
	return t[idx]
end

function ImperialWorkerNpc:showTouchPop(  )
	local nt = LuaNpcTalkType.Worker
	local dialog = self:getRandomDialogId()
	dialog = getLang(dialog)

	-- if true then
	-- 	CCCommonUtilsForLua:call("flyText", dialog)
	-- 	return
	-- end

	local dialogs = {dialog}
	local view = LuaNpcTalkView.create(dialogs, nt)
	if view ~= nil then
		PopupViewController:call("addPopupView", view)
	end
end

-- 根据当前状态确定下一个要行走的点
-- 自由行走时是随机出来的 
function ImperialWorkerNpc:fixStartEndPtIdx(  )
	-- MyPrint("ImperialWorkerNpc:fixStartEndPtIdx")
	local t = self:getPointTable()
	if self.state == NpcState.Working then
		local preEndPtIdx = self.endPtIdx
		self.curRouteIdx = self.curRouteIdx + 1
		if self.curRouteIdx <= #self.helpBuildData.route then
			self.endPtIdx = self.helpBuildData.route[self.curRouteIdx]
			if self.curRouteIdx > 1 then
				self.startPtIdx = preEndPtIdx
			else
				if self.startPtIdx == self.endPtIdx then
					self.startPtIdx = preEndPtIdx
				end
			end
		else
			if #self.helpBuildData.route > 0 then
				-- 找到宝箱所在的line 将另一端点当作endPtIdx
				local line = self.helpBuildData.line
				if line[1] == self.endPtIdx then
					self.endPtIdx = line[2]
				else
					self.endPtIdx = line[1]
				end
				self.startPtIdx = preEndPtIdx
			else
				if cc.pGetDistance(nowpos, t[self.startPtIdx].pos) > cc.pGetDistance(self.helpBuildData.endPt, t[self.startPtIdx].pos) then
					-- 此时需要调头
					self.endPtIdx = self.startPtIdx
					self.startPtIdx = preEndPtIdx
				end
			end
		end
	else
		self.startPtIdx = self.endPtIdx
		local spt = t[self.startPtIdx]
		self.endPtIdx = spt.linkPoint[math.random(1, #spt.linkPoint)]
	end

	-- MyPrint("ImperialWorkerNpc self.startPtIdx .. " .. tostring(self.startPtIdx))
	-- MyPrint("ImperialWorkerNpc self.endPtIdx .. " .. tostring(self.endPtIdx))
end

-- 1 左下  2 左上  3 右上  4 右下
function ImperialWorkerNpc:getCurrentDirection(  )

	if self.state == NpcState.Working 
		and self.helpBuildData.stage == HelpBuildStage.StageBuild
		then

		return self:getDirectionBySpEp(helpBuildData.endPt, helpBuildData.buildPos)

	end

	return self.super.getCurrentDirection(self)

end

function ImperialWorkerNpc:setGotoHelpBuild( helpBuildData )
	self.helpBuildData = helpBuildData
	self.state = NpcState.Working
	self.curRouteIdx = 0
	self.helpBuildData.stage = HelpBuildStage.StageWalk
	self:fixStartEndPtIdx()
	self:goMoving()
end


function ImperialWorkerNpc:getCurFrames(  )
	local direction = self:getCurrentDirection()
	local cnt = 1
	local key
	local firstframerepeatcnt = 0
	if self.state == NpcState.Listen then
		key = "stand"
		cnt = 17
	elseif self.state == NpcState.Thinking then
		key = "stand"
		cnt = 7
	elseif self.state == NpcState.Free then
		key = "walk"
		cnt = 8
	elseif self.state == NpcState.Working then
		if self.helpBuildData.stage == HelpBuildStage.StageWalk then
			key = "walk"
			cnt = 8
		else
			key = "work"
			cnt = 7
		end
	end
	return NpcController.getInstance():getCachedNpcFrames("tiejiang", direction, key, cnt, firstframerepeatcnt)
end
------------------------------------------------------------------------------------
------------------------------------------------------------------------------------
------------------------------------------------------------------------------------








------------------------------------------------------------------------------------
---------------------------Head---------------------------------------------
------------------------------------------------------------------------------------

function ImperialHeadNpc:getSpeed(  )
	return 30
end

function ImperialHeadNpc:showTouchPop(  )
	require("game.CommonPopup.NewFunTipsView")
	local view = NewFunTipsView.create("aaaaaa", "cq_2_9.png", "hahahahahaha")
	-- PopupViewController:call("addPopupView", view)
end

------------------------------------------------------------------------------------
------------------------------------------------------------------------------------
------------------------------------------------------------------------------------




------------------------------------------------------------------------------------
---------------------------召回npc---------------------------------------------
------------------------------------------------------------------------------------

RecallNpc = class("RecallNpc", ImperialNpcBase)

function RecallNpc:ctor(  )
	self.super.ctor(self)

	self:setLocalZOrder(2000)

	self.btn = CCLoadSprite:call("createSprite", "army_icon_bg.png")
	self.btn:setAnchorPoint(cc.p(0.5, 0))
	self.btn:setPositionY(20)
	self:addChild(self.btn)
	self.btn:setVisible(false)

	local baoxiang = CCLoadSprite:call("createSprite", "item302.png")
	baoxiang:setAnchorPoint(cc.p(0.5, 0.5))
	CCCommonUtilsForLua:call("setSpriteMaxSize", baoxiang, 45, true)
	baoxiang:setPosition(cc.p(self.btn:getContentSize().width * self.btn:getScaleX() * 0.5, self.btn:getContentSize().height * self.btn:getScaleY() * 0.5))
	self.btn:addChild(baoxiang)
end

function RecallNpc:onEnterFrame(  )
	self.super.onEnterFrame(self)
	if RecallController.getInstance():isCanRwdToday() then
		self.btn:setVisible(true)
	else
		self.btn:setVisible(false)
	end
end

function RecallNpc:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.touchLayer, x, y) then
		return true
	end
	if self.btn:isVisible() and isTouchInside(self.btn, x, y) then
		return true
	end
	return false
end

function RecallNpc:onTouchEnded( x, y )
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) < 10 then
		self:showTouchPop()				
	end
end

function RecallNpc:update(  )
	
end

function RecallNpc:setListen(  )
	
end

function RecallNpc:getPointTable(  )
	return RighteImperialPointTable
end

function RecallNpc:getSpeed(  )
	return 40
end

function RecallNpc:showTouchPop(  )
	MyPrint("RecallNpc:showTouchPop")
	require("game.recall.RecallView")
	local view = RecallView.create()
	PopupViewController:call("addPopupView", view)
end

function RecallNpc:getCurFrames(  )
	local direction = self:getCurrentDirection()
	local cnt = 1
	local key
	local firstframerepeatcnt = 0
	if self.state == NpcState.Listen then
		key = "stand"
		cnt = 1
	elseif self.state == NpcState.Thinking then
		key = "stand"
		cnt = 9
		firstframerepeatcnt = 9
	elseif self.state == NpcState.Free then
		key = "walk"
		cnt = 8
	elseif self.state == NpcState.Working then
		key = "stand"
		cnt = 1
	end
	return NpcController.getInstance():getCachedNpcFrames("pingmin", direction, key, cnt, firstframerepeatcnt)
end

------------------------------------------------------------------------------------
------------------------------------------------------------------------------------
------------------------------------------------------------------------------------









------------------------------------------------------------------------------------
-----------------------ImperialRwdBox-----------------------------------------------
------------------------------------------------------------------------------------

function ImperialRwdBox:ctor( rwdIdx )
	self.rwdIdx = rwdIdx
	self:setAnchorPoint(cc.p(0.5, 0.5))
	-- self:setContentSize(cc.size(50, 50))

	local par2 = ParticleController:call("createParticle", "SoiderPack_2")
	par2:setPositionY(-20)
	self:addChild(par2)

	local spr = CCLoadSprite:createSprite("icon_binding_FB.png")
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 50, true)
	self:addChild(spr)

	local par0 = ParticleController:call("createParticle", "SoiderPack_0")
	par0:setPositionY(-20)
	self:addChild(par0)
	local par1 = ParticleController:call("createParticle", "SoiderPack_1")
	par1:setPositionY(-20)
	self:addChild(par1)

	self.touchLayer = cc.Layer:create()
	local tsize = cc.size(60, 60)
	self.touchLayer:setContentSize(tsize)
	self.touchLayer:setAnchorPoint(cc.p(0, 0))
	self.touchLayer:setPosition(cc.p(-tsize.width * 0.5, -tsize.height * 0.5))
	self:addChild(self.touchLayer)

	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
		MyPrint("eventType", eventType)
		if eventType == "began" then
			if isTouchInside(self.touchLayer, x, y) then
				self.startTouchPt = cc.p(x, y)
				return true
			end
		elseif eventType == "moved" then
		else
			if isTouchInside(self.touchLayer, x, y) and cc.pGetDistance(cc.p(x, y), self.startTouchPt) < 10 then
				MyPrint("isTouchInside end")
				local scene = ImperialScene:call("getInstance")
				MyPrint("scene", scene)
				if nil ~= scene then
					local ret = scene:callNpcGetRwd(self)
					if ret == true then
						self.touchLayer:setTouchEnabled(false)
					end
				end
			end
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(true)
	
	self.bg = CCLoadSprite:call("createSprite", "imp_shadow.png")
	self.bg:setScale(0.6)
	self.bg:setOpacity(125)
	self.bg:setPositionY(0)
	self:addChild(self.bg)
end


------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------










------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------
--------------------HeroBuildTmpTouchHandler-----------------------------------------
------------------------------------------------------------------------------------------

HeroBuildTmpTouchHandler = class("HeroBuildTmpTouchHandler", function (  )
	return cc.Node:create()
end)

function HeroBuildTmpTouchHandler:ctor(  )
	self.touchLayer = cc.Layer:create()
	local tsize = cc.size(400, 400)
	self.touchLayer:setContentSize(tsize)
	self.touchLayer:setAnchorPoint(cc.p(0, 0))
	self.touchLayer:setPosition(cc.p(-tsize.width * 0.5, -tsize.height * 0.5))
	self:addChild(self.touchLayer)

	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			if isTouchInside(self.touchLayer, x, y) then
				MyPrint("HeroBuildTmpTouchHandler isTouchInside layer")
				self.startTouchPt = cc.p(x, y)
				return true
			end
		elseif eventType == "moved" then
		else
			if isTouchInside(self.touchLayer, x, y) and cc.pGetDistance(cc.p(x, y), self.startTouchPt) < 10 then
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("137782"))
			end
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
end





------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------
--------------------TmpHeadNpc-----------------------------------------
------------------------------------------------------------------------------------------

TmpHeadNpc = class("TmpHeadNpc", function (  )
	return cc.Node:create()
end)

function TmpHeadNpc:ctor(  )
	MyPrint("TmpHeadNpc:ctor")
	self.touchLayer = cc.Layer:create()
	local tsize = cc.size(70, 70)
	self.touchLayer:setContentSize(tsize)
	self.touchLayer:setAnchorPoint(cc.p(0, 0))
	self.touchLayer:setPosition(cc.p(-tsize.width * 0.5, -tsize.height * 0.5))
	self:addChild(self.touchLayer)

	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
		MyPrint("TmpHeadNpc eventType", eventType)
		if eventType == "began" then
			MyPrint("TmpHeadNpc began", x, y)
			if isTouchInside(self.touchLayer, x, y) then
				MyPrint("TmpHeadNpc isTouchInside layer")
				self.startTouchPt = cc.p(x, y)
				return true
			end
		elseif eventType == "moved" then
		else
			if isTouchInside(self.touchLayer, x, y) and cc.pGetDistance(cc.p(x, y), self.startTouchPt) < 10 then
				MyPrint("TmpHeadNpc isTouchInside end")
				self:showTouchPop()
			end
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	self:setPosition(cc.p(-2100, 1900))
	self:setLocalZOrder((ImperialData.TopSceneHeight - self:getPositionY() / 2) / 2)

	self.body = CCLoadSprite:call("createSprite", "tmp_head_npc.png")
	self.body:setAnchorPoint(cc.p(0.5, 0.5))
	self.body:setScale(1.2)
	self:addChild(self.body)

	self.bg = CCLoadSprite:call("createSprite", "imp_shadow.png")
	self.bg:setScale(0.6)
	self.bg:setOpacity(125)
	self.bg:setPositionY(-25)
	self:addChild(self.bg)
end

function TmpHeadNpc:showTouchPop(  )
	local dialog = CCCommonUtilsForLua:call("getPropById", "181000", "dialog")
	dialog = getLang(dialog)
	local icon = "sijiaolou.png"
	local title = getLang("169601")
	require "game.CommonPopup.NewFunTipsView"
	local view =  NewFunTipsView.create(title, icon, dialog)
	if nil ~= view then
		PopupViewController:call("addPopupView", view)
	end
end


------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------
--------------------KaiChengNpc-----------------------------------------
------------------------------------------------------------------------------------------

KaiChengNpc = class("KaiChengNpc", function (  )
	return cc.Node:create()
end)

-- type == 0 上面 
-- type == 1 下面
function KaiChengNpc:ctor( btype )	
	-- local data = KaiChengNpcDatas[idx]

	self.body = CCLoadSprite:call("createSprite", "Friend_apply_icon.png")
	self.body:setAnchorPoint(cc.p(0.5, 0.5))
	self:addChild(self.body)

	local idx = math.random(1, 100)
	local direction
	if btype == 0 then
		if idx >= 50 then
			direction = 2
		elseif idx < 30 then
			direction = 1
		else
			direction = 3
		end
	else
		if idx > 60 then
			direction = 3
		elseif idx > 20 then
			direction = 2
		else 
			direction = 1
		end
	end

	local key
	local cnt
	local keyidx = math.random(1, 4)
	if keyidx == 1 then
		key = "guzhang"
		cnt = 8
	elseif keyidx == 2 then
		key = "huanhu"
		cnt = 6
	elseif keyidx == 3 then
		key = "huishou"
		cnt = 5
	else
		key = "zhuwei"
		cnt = 7
	end

	local frames = NpcController.getInstance():getCachedNpcFrames("pingmin", direction, key, cnt, 0)
	local framecnt = math.random(8, 10)
	local dt = 1.0 / framecnt
	self.body:stopAllActions()
	if nil == frames or #frames == 0 then
		self.body:setVisible(false)
	else
		self.body:setVisible(true)
		self.body:setSpriteFrame(frames[1])

		local animation = cc.Animation:createWithSpriteFrames(frames, dt)
		local animate = cc.Animate:create(animation)
		self.body:runAction(cc.RepeatForever:create(animate))
	end

	self.bg = CCLoadSprite:call("createSprite", "imp_shadow.png")
	self.bg:setScale(0.3)
	self.bg:setOpacity(125)
	self.bg:setPositionY(-15)
	self:addChild(self.bg)
end
