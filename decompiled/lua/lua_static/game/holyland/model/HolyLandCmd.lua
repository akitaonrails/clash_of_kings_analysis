
local HolyLandCmd = class('HolyLandCmd')
require("CommonLib.Network.NetworkConnector")

function HolyLandCmd:ctor()
    self.control = OLegendItemController:getInstance()
end

function HolyLandCmd:createNewConnection(params)
	if self.networkConnector then return end
	self.userCrossToken = params.userCrossToken
	self.zone = params.serverInfo.zone
	self.crossUid = params.crossUid
	self.ip = params.serverInfo.ip
	self.port = tonumber(params.serverInfo.port)
	self.networkConnector = NetworkConnector.new(self.ip, self.port)
	self.networkConnector:setEventCallback(function(eventType, data)
		self:onServerEvent(eventType, data)
	end)

	self.networkConnector:setRawDataEventCallback(function(eventType, data,dict)
		self:onServerRawEvent(eventType, data,dict)
	end)
	self.networkConnector:connectToServer()
end

function HolyLandCmd:closeConnection()
	if self.networkConnector then
		self.networkConnector:destroy()
		self.networkConnector = nil
		utils.requestServer('commongame.serverType', nil, nil, function ( tbl )
			local type = tbl.serverType
			HolyLandController.getInstance():onLeaveChat(type)
			
		end )
	end
end

function HolyLandCmd:setAllowReconnect(allow)
	if self.networkConnector then
		self.networkConnector:setAllowReconnect(allow)
	end
end

function HolyLandCmd:onServerEvent(eventType, data)
	print("onServerEvent eventType="..eventType)
	if eventType == NetworkConnector.EventType.CONNECT_SUCCESS then
		-- 连接成功，开始登陆
		gNotifierCenter:trigger("connection_created", {ip=self.ip, port=self.port})
		self.networkConnector:login(self.zone, self.crossUid, {stToken=self.userCrossToken})
	elseif eventType == NetworkConnector.EventType.LOGIN then
		-- 登陆成功，可以开始发命令，但实际情况是服务器需要经过一个初始化，当服务器向客户端下发初始化完成事件后才能发送命令
	end
end

function HolyLandCmd:onServerRawEvent(eventType, data,dict)
	if eventType == NetworkConnector.EventType.EXTENSION_RESPONSE then
		print("onServerRawEvent cmd="..data.cmd)
		if data.cmd == "init" then
			-- 服务器初始化完成，可以开始发送命令了
			local params = data.params
			self:initCmd(params)
			-- 如果在别的战场先离开
			HolyLandController.getInstance():onLeavePreBattle()
			--local function chatInit ()
				GlobalData:call("setServerType", ServerType.SERVER_HOLYLAND_BATTLE_TEST)
				ToNewServerController.getInstance():chatInitFinishHandler()
			-- end
			-- local scene = cc.Director:sharedDirector():getRunningScene()
			-- runTimeDelayFunc(scene, chatInit, 5)
			
		    gNotifierCenter:trigger("init.finish",params)
			HolyLandController.getInstance():onChangeStage(params.stateInfo)
		elseif data.cmd == "push.sanctuary.user.move" then
			self:onUserStartMove(data.params)
		elseif data.cmd == "push.sanctuary.user.move.over" then
			self:onUserMoveFinished(data.params)
		elseif data.cmd == "push.sanctuary.user.back" then
			self:onUserStartMoveBack(data.params)
		elseif data.cmd == "push.sanctuary.user.back.over" then
			self:onUserMoveBackFinished(data.params)
		elseif data.cmd == "push.sanctuary.fight" then	
			self:onFightPush(data.params)
		elseif data.cmd == "push.sanctuary.fight.city" then	
			self:onFightCityPush(data.params)
		elseif data.cmd == "push.sanctuary.army.back" then
			self:onArmyBack(data.params)
		elseif data.cmd == "push.sanctuary.army.back.over" then
			self:onArmyBackOver(data.params)
		elseif data.cmd == "push.sanctuary.heal" then
			self:onArmyStartHeal(data.params)
		elseif data.cmd == "push.sanctuary.heal.over" then
			self:onArmyHealOver(data.params)
		elseif data.cmd == "push.sanctuary.stop.all.fight" then
			self:onStopAllFight(data.params)
		elseif data.cmd == "push.sanctuary.fight.over" then
			--self:onStopAllFight(data.params)
		elseif data.cmd == "push.sanctuary.army.march" then
			self:onArmyMarch(data.params)
		elseif data.cmd == "push.sanctuary.muster.over" then
			self:onMusterOver(data.params,dict)
		elseif data.cmd == "push.sanctuary.fight.state" then
			HolyLandController.getInstance():onChangeStage(data.params)
		elseif data.cmd == "push.sanctuary.cancel.commission" then
			HolyLandController.getInstance():onAllQueueCommissionCanceled(data.params.commissionNum, data.params.commissionState)
		elseif data.cmd == "push.sanctuary.reset.commission" then
			HolyLandController.getInstance():setCommissionData(data.params.commissionNum, data.params.commissionNumMax)
		elseif data.cmd == "push.sanctuary.declare.war" then
			gNotifierCenter:trigger("push.sanctuary.declare.war", data)
			gNotifierCenter:trigger("push.sanctuary.declare.war.red", 1)
		elseif data.cmd == "push.sanctuary.army.assemble" then
			dump(data.params, "push.sanctuary.army.assemble")
			gNotifierCenter:trigger("sanctuaryArmy.muster", data.params)
		elseif data.cmd == "push.sanctuary.army.cancel.assemble" then
			dump(data.params, "push.sanctuary.army.cancel.assemble")
			if not HolyLandController.getInstance():getSelfQueueDataByUuid(data.params.uuid) then
				-- 如果是自己的队伍取消集结,则不通过推送触发,而是在发起取消集结的回调里触发
				gNotifierCenter:trigger("sanctuaryArmy.cancelMuster", data.params)
			end
		elseif data.cmd == "push.sanctuary.camp.nodes" then
			HolyLandController.getInstance():onSameCampNodeChanged(data.params.camp, data.params.nodeId, data.params.isAdd)
		elseif data.cmd == "push.sanctuary.node.change" then
			gNotifierCenter:trigger("push.sanctuary.node.change", data.params)
		elseif data.cmd == "push.sanctuary.army.march.arrive" then
			self:onMarchOver(data.params)
		elseif data.cmd == "push.sanctuary.user.head.change" then
			gNotifierCenter:trigger("push.sanctuary.user.head.change", data.params)
		elseif data.cmd == "push.sanctuary.milestone.red" then
			gNotifierCenter:trigger("push.sanctuary.milestone.red", true)
		elseif data.cmd == "push.sanctuary.build.node.detail" then
			dump(data.params, "push.sanctuary.build.node.detail")
        	self:reqBuildingDetail(data.params.nodeId)
		elseif data.cmd == "push.leave.ckf" then
			-- 赛季进入over阶段,玩家需要被踢下线
			gNotifierCenter:trigger("push.leave.ckf")
		end
	end
end

function HolyLandCmd:initCmd(params)
	HolyLandController:getInstance():getConfigModel():setSameCampNodes(params.nodes)
	HolyLandController:getInstance():setSelfLordData(params)
	local cityConfig = HolyLandController:getInstance():getConfigModel():getCityConfigByIndex(tonumber(params.user.nodeId))
	-- if params.user.startTime then
	-- 	local data = {
	-- 		uid = params.user.uid,
	-- 		state = params.user.state,
	-- 		targetId = params.user.targetId,
	-- 		startId = params.user.nodeId,
	-- 		startTime = params.user.startTime,
	-- 		endTime = params.user.endTime,
	-- 		totalTime = params.user.totalTime,
	-- 		kingdomGroup = params.user.kingdomGroup,-- 0; // 国王 1 ; // 官员 2; // 其他
	-- 	}
	-- 	HolyLandController:getInstance():upUserData(data)
	-- 	local dict = luaTableToDict(data)
	-- 	CCSafeNotificationCenter:postNotification("on_init_callback", dict)
	-- end
	gNotifierCenter:trigger("on_init_callback", params)

	HolyLandController.getInstance():getCmdManager():reqWarSituation()

	if HolyLandController:getInstance():hasCityStaticData() then
		HolyLandMapView:call("instance"):serverInited(params)
	else
		self:reqCityStaticData(function(data)
			HolyLandController:getInstance():setCityStaticData(data)
			HolyLandMapView:call("instance"):serverInited(params)
		end)
	end
end

function HolyLandCmd:trySendCmd()
	self:requestServer("sanctuaryCross.test", nil, function(cmd, data)
		
	end)
end

function HolyLandCmd:reqServerTime()
	local ts = cc.utils:gettime()
	self:requestServer("sanctuaryCross.curTime", nil, function(cmd, data)
		if data.errorCode then return end
		local tr = cc.utils:gettime()
		if tr - ts > 0.2 then
			print("serverTimeTest tr >> ts ditch it")
			return
		end
		HolyLandController.getInstance():syncServerTime(data.curTime)
	end)
end

function HolyLandCmd:reqStageData(type)
	utils.requestServer('scanctuary.data', nil, nil, function ( tbl )
		if tbl.errorCode then
			CCCommonUtilsForLua:call("flyText", tbl.errorCode)
			return
		end
		local fightZone = tbl.fightZone and tbl.fightZone or tbl
		fightZone.haveUserData = tbl.haveUserData
		if type == 1 then
			HolyLandController:getInstance():setStageData(fightZone)
			HolyLandController:getInstance():changeEntranceState(fightZone)
			return
		end
		if tonumber(fightZone.mainState) > NB_BATTLE_STAGE.NB_STAGE_MATCH and tbl.haveUserData and tbl.haveUserData == "0" then
            CCCommonUtilsForLua:call("flyText", getLang("53107910"))
			return
		end
		HolyLandController:getInstance():checkStage(fightZone)

		local default = cc.UserDefault:getInstance():getStringForKey("holyland_season", "0") 
		if tbl.season and tonumber(tbl.season) ~= tonumber(default) then
			 cc.UserDefault:getInstance():setStringForKey("holyland_search", "0")
			cc.UserDefault:getInstance():setStringForKey("holyland_season", tbl.season) 
		end
		
	end )
end

function HolyLandCmd:startCreateNewConnection()
	if not HolyLandController:getInstance():checkRes() then
		return 
	end
	HolyLandController:getInstance():loadRes()
	utils.requestServer('scanctuary.crossServerInfo', nil, nil, function (tbl)
		self:createNewConnection(tbl)
	end)
end

-- 请求城点数据
function HolyLandCmd:reqWorldGet(node_str)
    self:requestServer("sanctuaryBuilding.small", {node=node_str}, function(cmd, data)
		for key,v in pairs(data.info) do
			HolyLandController:getInstance():setCityServerData(v.nodeId,v)
		end
	end)
end

-- 请求与城相关的各种静态数据
function HolyLandCmd:reqCityStaticData(callback)
	self:requestServer("sanctuaryBuilding.all", nil, function(cmd, data)
		if callback then
			callback(data)
		end
	end)
end

-- 迁城
function HolyLandCmd:reqMoveCity(nodeId, route)
	local path = tostring(route[1])
	for i=2,#route do
		path = string.format("%s;%d", path, route[i])
	end
    self:requestServer("sanctuaryCross.move", {targetId=CCInteger:create(nodeId), movePath=path}, function(cmd, data)
		if data.errorCode then
			CCCommonUtilsForLua:call("flyText", getLang(data.errorCode))
			return
		end
		--self:onUserStartMove(data)
	end)
end

-- 取消移动（返回）
function HolyLandCmd:reqRecall()
    self:requestServer("sanctuaryCross.back", nil, function(cmd, data)
        -- dump(data, "sanctuaryCross.back")
		gNotifierCenter:trigger("push.sanctuary.user.back", data)
	end)
end

-- 建筑点详细信息
function HolyLandCmd:reqBuildingDetail(nodeId)
	if nodeId == nil then
		return
	end
    self:requestServer("sanctuaryBuilding.buildingDetail", {node=tostring(nodeId)}, function(cmd, data)
		if data.errorCode then
			return
		end
		-- dump(data.info, "buildingDetail")
        HolyLandController:getInstance():setCityDetail(data)
	end)
end

-- 宣战
function HolyLandCmd:reqDeclareWar(nodeId)
    self:requestServer("sanctuaryCross.declareWar", {targetId=CCInteger:create(nodeId)}, function(cmd, data,dict)
		if data.errorCode then
			CCCommonUtilsForLua:call("flyText", getLang(data.errorCode))
			return
		end
		CCCommonUtilsForLua:call("flyHint", "", "", "宣战成功")
		CCSafeNotificationCenter:postNotification("sanctuaryCross.declareWar", dict)
		
	end)
end

-- 出征
function HolyLandCmd:reqMarch(nodeId,type,index)
    self:requestServer("sanctuaryArmy.march", {targetId=CCInteger:create(tonumber(nodeId)),type=CCInteger:create(type),index=tostring(index)}, function(cmd, data)
		if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
	end)
end


-- 军情
function HolyLandCmd:reqWarSituation()
    self:requestServer("sanctuaryCross.warSituation", nil, function(cmd, data, dict)
		if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
		HolyLandController:getInstance():setOwnCarriageData(data)
		gNotifierCenter:trigger("sanctuaryCross.warSituation", dict)
		--CCSafeNotificationCenter:postNotification("sanctuaryCross.warSituation", dict)
	end)
end

---点的队列信息
function HolyLandCmd:reqMarchInfo(nodeId)
	self:requestServer("sanctuaryBuilding.marchInfo", {node=CCString:create(tostring(nodeId))}, function(cmd, data)
		if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
		dump(data, "marchInfo", 6)
		gNotifierCenter:trigger("sanctuaryBuilding.marchInfo", data)
	end)
end

---请求参加集结
function HolyLandCmd:reqJoinAssemble(targetId,index)
	print(string.format("reqJoinAssemble %d, %d", targetId, index))
	self:requestServer("sanctuaryArmy.muster", {index=CCInteger:create(index),targetId=CCInteger:create(tonumber(targetId))}, function(cmd, data)
		if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
		--gNotifierCenter:trigger("sanctuaryArmy.muster", data)
	end)
end


---请求取消集结
function HolyLandCmd:reqCancelAssemble(index)
	self:requestServer("sanctuaryArmy.cancelMuster", {index=CCInteger:create(index)}, function(cmd, data)
		if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
		HolyLandController.getInstance():onArmyCancelMuster(data)
	end)
end

function HolyLandCmd:reqSaveQueue(index, dragonId, generalId, soldiers, bookUuid, power)
	local params = {
        index = CCInteger:create(index),
        petDragonUid = dragonId,
        generalId = generalId,
        soldiers = soldiers,
        power = CCLong:create(power),
        battleBookUuid = bookUuid
    }
	self:requestServer("sanctuaryArmy.save",params,function(cmd,data)
		if data.errorCode then
			
			CCCommonUtilsForLua:call("flyHint", "", "",getLang(data.errorCode))
			return
		end
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("115894"))	-- 保存成功
		HolyLandController.getInstance():setSingleSelfQueueData(data)
		gNotifierCenter:trigger("sanctuaryArmy.save",data)
	end)
end

function HolyLandCmd:reqCommission(queueIndex)
	self:requestServer("sanctuaryArmy.commission", {index=CCInteger:create(queueIndex)}, function(cmd, data)
		if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
		HolyLandController.getInstance():onCommissionStateChanged(data)
		HolyLandController.getInstance():setCommissionData(data.commissionNum)
	end)
end

function HolyLandCmd:reqCancelCommission(queueIndex)
	self:requestServer("sanctuaryArmy.cancelCommission", {index=CCInteger:create(queueIndex)}, function(cmd, data)
		if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
		HolyLandController.getInstance():onCommissionStateChanged(data)
		HolyLandController.getInstance():setCommissionData(data.commissionNum)
	end)
end

function HolyLandCmd:reqAddCommissionTimes(deltaTimes)
	self:requestServer("sanctuaryArmy.addCommissionNum", {num=CCInteger:create(deltaTimes)}, function(cmd, data)
		if data.errorCode then
			print("addCommissionNum error", data.errorCode)
			return
		end
		HolyLandController.getInstance():setCommissionData(data.commissionNum)
	end)
end

function HolyLandCmd:reqArmyBack(queueIndex)
	self:requestServer("sanctuaryArmy.back", {index=CCInteger:create(queueIndex)}, function(cmd, data)
		if data.errorCode and data.errorCode ~= "" then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
		HolyLandController.getInstance():onCommissionStateChanged(data)
	end)
end

function HolyLandCmd:reqSetTips(nodeId, tipsId)
	self:requestServer("sanctuaryCross.tips", {nodeId=CCInteger:create(nodeId), tipsId=tostring(tipsId)}, function(cmd, data)
		if data.flag then
			HolyLandController.getInstance():setCityTipsId(nodeId, tipsId)
		else
			print("failed to set tips for nodeId", nodeId, tipsId)
		end
	end)
end

---请求阵营列表
function HolyLandCmd:reqChangeCamp()
	self:requestServer("sanctuaryCross.campList", {}, function(cmd, data,dict)
		if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
	
		CCSafeNotificationCenter:postNotification("sanctuaryCross.campList", dict)
	end)
end

---申请阵营
function HolyLandCmd:reqApplyCamp(toCampId)
	self:requestServer("sanctuaryCross.applyCamp", {toCampId=CCInteger:create(tonumber(toCampId))}, function(cmd, data,dict)
		if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
		
		CCSafeNotificationCenter:postNotification("sanctuaryCross.applyCamp", dict)
	end)
end

function HolyLandCmd:reqApplyCampList()
	self:requestServer("sanctuaryCross.applyCampList", {}, function(cmd, data,dict)
		if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
		
		CCSafeNotificationCenter:postNotification("sanctuaryCross.applyCampList", dict)
	end)
end

function HolyLandCmd:reqGetDefInfoByNode(nodeId,page)
	self:requestServer("sanctuaryBuilding.getDefInfoByNode", {node=CCInteger:create(nodeId),page=CCInteger:create(tonumber(page))}, function(cmd, data,dict)
		if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
		
		CCSafeNotificationCenter:postNotification("sanctuaryBuilding.getDefInfoByNode", dict)
	end)
end

--分页获取集结的部队数据
function HolyLandCmd:reqGetAssembleArmyInfo(nodeId,page,targetNode)
	self:requestServer("sanctuaryBuilding.getAssembleArmyInfo", {node=CCInteger:create(nodeId),page=CCInteger:create(tonumber(page)),targetNode=CCInteger:create(tonumber(targetNode))}, function(cmd, data,dict)
		if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
		
		CCSafeNotificationCenter:postNotification("sanctuaryBuilding.getAssembleArmyInfo", dict)
	end)
end

function HolyLandCmd:reqAgreeApplyCamp(toUid,opt)
	self:requestServer("sanctuaryCross.agreeApplyCamp", {toUid=CCString:create(toUid),opt=CCInteger:create(tonumber(opt))}, function(cmd, data,dict)
		if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
		if data.opt == 2 then
			--LuaController:flyHint("", "", getLang("53107849",data.toUid))
		elseif data.opt == 3 then
			--LuaController:flyHint("", "", getLang("53107850",data.toUid))
		end

		CCSafeNotificationCenter:postNotification("sanctuaryCross.agreeApplyCamp", dict)
	end)
end

function HolyLandCmd:reqJoinCamp(toUid)
	self:requestServer("sanctuaryCross.joinCamp", {toCampId=CCString:create(toUid)}, function(cmd, data,dict)
		if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
		
		CCSafeNotificationCenter:postNotification("sanctuaryCross.agreeApplyCamp", dict)
	end)
end

function HolyLandCmd:reqCampNodeWorldId()
	self:requestServer("sanctuaryBuilding.getCampNodeWorldId", {}, function(cmd, data,dict)
		if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
		
		CCSafeNotificationCenter:postNotification("sanctuaryBuilding.getCampNodeWorldId", dict)
	end)
end

function HolyLandCmd:requsetSanctuaryArmy()
    local pramrs = {}
    self:requestServer("sanctuaryArmy.getAllArmy",pramrs,function(cmd,data)
       
        HolyLandController.getInstance():updateSanctuaryArmy(data)
		gNotifierCenter:trigger("sanctuaryArmy.getAllArmy",data)
        end 
    )
end 

-- 获取阵营排行
function HolyLandCmd:requsetCampRank()
    self:requestServer("sanctuary_rank.getAllCampDataView", nil,function(cmd,data)
		if data.errorCode then
			return
		end
		gNotifierCenter:trigger("sanctuary_rank.getAllCampDataView", data)
    end)
end

-- 获取阵营内成员
function HolyLandCmd:requestCampMemberData()
	self:requestServer("sanctuary_rank.getCampDataView", nil,function(cmd,data)
		gNotifierCenter:trigger("sanctuary_rank.getCampDataView", data)
    end)
end

-- 获取阵营进度奖励数据
function HolyLandCmd:requestCampRewardData()
	self:requestServer("sanctuary_rank.getCampRewardView", nil,function(cmd,data)
		if data.errorCode then
			return
		end
		gNotifierCenter:trigger("sanctuary_rank.getCampRewardView", data)
    end)
end

-- 领取阵营奖励(进度奖励)
function HolyLandCmd:getCampReward(rewardId, rewardConfigId)
	self:requestServer("sanctuary_rank.campReward", {taskId=rewardConfigId},function(cmd,data)
		if not data.success then
			return
		end
		data.rewardId = rewardId
		data.rewardConfigId = rewardConfigId
		gNotifierCenter:trigger("sanctuary_rank.campReward", data)
    end)
end

-- 设置阵营icon
function HolyLandCmd:setCampIcon(icon)
	self:requestServer("sanctuaryCross.setIcon", {icon=icon},function(cmd,data)
		if not data.success then
			return
		end
		data.icon = icon
		gNotifierCenter:trigger("sanctuaryCross.setIcon", data)
    end)
end

-- 请求阵营里程碑数据
function HolyLandCmd:reqMileStoneData()
	self:requestServer("sanctuary_milestone.get_san_milestone_task", nil,function(cmd,data)
		if data.errorCode then
			return
		end
		gNotifierCenter:trigger("sanctuary_milestone.get_san_milestone_task", data)
    end)
end

function HolyLandCmd:reqGetMileStoneReward(milestoneUuid)
	self:requestServer("sanctuary_milestone.san_milestone_reward", {uuid=milestoneUuid},function(cmd,data)
		if not data.success then
			print("sanctuary_milestone.san_milestone_reward error")
			return
		end
		gNotifierCenter:trigger("sanctuary_milestone.san_milestone_reward", {uuid=milestoneUuid})
    end)
end

-- 获取剩余宣战次数
function HolyLandCmd:reqGetDeclareWarTimes(cb)
	self:requestServer("sanctuaryCross.getDeclareWar", nil,function(cmd,data)
		cb(data.declareWarNum or -1)
    end)
end

function HolyLandCmd:requestServer(cmd, parmas, callback)
	if self.networkConnector then
    	self.networkConnector:sendCmd(cmd, parmas,callback)
	else
		print("network not inited")
	end
end

-----------------------------BPCMD--------------------------------
--请求主界面数据
function HolyLandCmd:sendCmdGetData(activityId,type)
   self:requestServer("sanctuary_bp.getData", {}, function(cmd, data,dict)
		if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
		if type == 0 then
			local view = Drequire("game.holyland.bp.HolyLandBPView"):create(ActivityType.BLESS_TYPE_1,dict)
    		PopupViewController:addPopupView(view)
		else
			CCSafeNotificationCenter:postNotification("MsgActivityHolyLandGetData", dict)
		end
	end)
end

--一键领取等级界面奖励

function HolyLandCmd:sendCmdGetLevelReward(activityId)
     self:requestServer("sanctuary_bp.getBpReward", {level=CCInteger:create(tonumber(-1))}, function(cmd, data,dict)
		if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
		
		CCSafeNotificationCenter:postNotification("MsgActivityBlessingGetLevelRewardSucc", dict)
	end)
end

--键领取tab2/tab3任务界面奖励
function HolyLandCmd:sendCmdGetTasksReward(activityId, taskId, type)
    self:requestServer("sanctuary_bp.getTaskReward", {taskId=CCString:create(taskId),type=CCInteger:create(tonumber(type))}, function(cmd, data,dict)
		if data.errorCode then
			LuaController:flyHint("", "", getLang(data.errorCode))
			return
		end
		
		CCSafeNotificationCenter:postNotification("MsgActivityBlessingGetTasksRewardSucc", dict)
	end)
end

----------------------------------------------------


------------------------- 推送 -----------------------
---
---战斗结果推送
function HolyLandCmd:onFightPush(params)
	dump(params, "onFightPush")
	-- HolyLandController.getInstance():refQueueInfo(params.atk)
	-- HolyLandController.getInstance():refQueueInfo(params.def)
	if params.def.isNPC then
		params.def.armyState = 5
		params.def.targetId = params.def.nodeId
		params.def.startTime = 0
		params.def.endTime = 0
		params.def.ctWinNum = 0
		params.def.type = 0
	elseif params.def.type == NB_BATTLE_MARCH_TYPE.DEF then
		params.def.targetId = params.def.nodeId
	end
	gNotifierCenter:trigger("push.sanctuary.fight", params)
end

---战斗打城结果推送
function HolyLandCmd:onFightCityPush(params)
	gNotifierCenter:trigger("push.sanctuary.fight.city", params)
end

---部队撤退推送
function HolyLandCmd:onArmyBack(params)
	dump(params, "onArmyBack")
	print("onArmyBack 1")
	local deltaTime = params.startTime - HolyLandController.getInstance():getServerTime() * 1000
	if deltaTime > 0 then
		print("onArmyBack 2")
		local handle
		handle = scheduleScriptFunc(nil, function()
			HolyLandController.getInstance():onMarchBackPush(params)
			unscheduleScriptFunc(handle)
		end, deltaTime/1000)
	else
		print("onArmyBack 3")
		HolyLandController.getInstance():onMarchBackPush(params)
	end
end

function HolyLandCmd:onArmyBackOver(params)
	HolyLandController.getInstance():onArmyBackOver(params)
end

function HolyLandCmd:onArmyStartHeal(params)
	dump(params, "push.sanctuary.heal")
	HolyLandController.getInstance():onArmyStartHeal(params)
end

function HolyLandCmd:onArmyHealOver(params)
	dump(params, "onArmyHealOver")
	HolyLandController.getInstance():onArmyHealOver(params)
end

-- 部队出征推送
function HolyLandCmd:onArmyMarch(params)
	HolyLandController.getInstance():onMarchPush(params)
end

function HolyLandCmd:onMarchOver(params)
	HolyLandController.getInstance():onMarchOver(params)
end

function HolyLandCmd:onStopAllFight(params)
	dump(params, "onStopAllFight")
	gNotifierCenter:trigger("push.sanctuary.stop.all.fight", params.nodeId)
end

function HolyLandCmd:onMusterOver(params,dictData)
	local tbl = dictToLuaTable(dictData)
	CCSafeNotificationCenter:postNotification("push.sanctuary.muster.over", dictData)
end

function HolyLandCmd:onUserStartMove(params)
	dump(params, "onUserStartMove")
	gNotifierCenter:trigger("push.sanctuary.user.move", params)

	local cityDetail = HolyLandController.getInstance():getCityDetail()
    self:reqBuildingDetail(cityDetail.info.nodeId)
end

function HolyLandCmd:onUserMoveFinished(params)
	dump(params, "onUserMoveFinished")
	gNotifierCenter:trigger("push.sanctuary.user.move.over", params)
end

function HolyLandCmd:onUserStartMoveBack(params)
	dump(params, "onUserStartMoveBack")
	gNotifierCenter:trigger("push.sanctuary.user.back", params)
end

function HolyLandCmd:onUserMoveBackFinished(params)
	dump(params, "onUserMoveBackFinished")
	gNotifierCenter:trigger("push.sanctuary.user.back.over", params)
end

function HolyLandCmd:onChangeStage(params)
	local data = params
	HolyLandController:getInstance():changeEntranceState(params.mainState)
end

return HolyLandCmd

