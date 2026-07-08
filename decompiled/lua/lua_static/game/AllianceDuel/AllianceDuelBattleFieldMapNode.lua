-- 联盟对决地图layer
local AllianceDuelBattleFieldMapNode = class("AllianceDuelBattleFieldMapNode",
	function() 
		return cc.Layer:create()
	end
)

local attFlagPoints = {{130,1750}, {430, 1850}, {800, 1800}} 

function AllianceDuelBattleFieldMapNode:create(params)
	local view = AllianceDuelBattleFieldMapNode.new()
	Drequire("game.AllianceDuel.AllianceDuelBattleFieldMapNode_ui"):create(view, 0)
	if view:initView(params) then
		return view
	end
end

function AllianceDuelBattleFieldMapNode:initView(params)
	self.adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
	self.adCtrl:getPointPos()
	self.castlePoints = self.adCtrl.m_castlePoints
	self.cityPoints = self.adCtrl.m_cityPoints
	self.m_params = params 
	self.adCtrl:setOccupyIndex(-1)
	self:addPoints()
	self:showCloudAni()
	self.m_battleAniSpeed = 1 -- 动画几倍速度
	
	if self.m_params.battlePeriod < self.adCtrl.m_battlePeriod.fight then
		-- 准备期和布局期
		self:refreshPoints(self.m_params)
	else
		-- 战斗期和回放期
		self:setFightCastleInfo(self.m_params)
	end
	return true
end

-- 添加地图点信息
function AllianceDuelBattleFieldMapNode:addPoints()
	for k, v in pairs(self.castlePoints) do
		for i, t in pairs(v) do
			local params = {point = cc.p(k, i), castleType = 0, period = self.m_params.battlePeriod, info = self.m_params} -- 要塞类型
			local pointNode = Drequire("game.AllianceDuel.AllianceDuelCastleNode"):create(params)
			pointNode:setPosition(cc.p(t[1],t[2]))
			pointNode:setName("point_" .. params.point.x .. "_" .. params.point.y)
			self.ui.m_layerCastle:addChild(pointNode,1)
		end
	end

	for k, v in pairs(self.cityPoints) do
		local params = {point = cc.p(k, k), castleType = 1, info = self.m_params} -- 主城类型
		local pointNode = Drequire("game.AllianceDuel.AllianceDuelCastleNode"):create(params)
		pointNode:setPosition(cc.p(v[1],v[2]))
		pointNode:setName("city_" .. params.point.x .. "_" .. params.point.y)
		self.ui.m_layerCastle:addChild(pointNode,1)
	end

	-- 布局期和模拟期看到对应路是先攻还是先守
	if self.m_params.battlePeriod == self.adCtrl.m_battlePeriod.prepare 
	or self.m_params.battlePeriod == self.adCtrl.m_battlePeriod.simulate then 
		if self.m_params.attack then
			local str = self.m_params.attack
			local arr = string.split(str, ",")
			local flip_config = {
				["0"] = {true, false, true} , -- 先防守
				["1"] = {false, false, true} , -- 先进攻
			}
			for i=1, #arr do
				local num = string.sub(arr[i], string.find(arr[i], "%d"))
				local spr = nil
				local temp_i = "0"
				if self.m_params.myside == num or self.m_params.side == num then -- 先攻
					spr = CCLoadSprite:call("createSprite", "alliance_duel_arrow_blue.png")
					temp_i = "1"
				else --先守
					spr = CCLoadSprite:call("createSprite", "alliance_duel_arrow_red.png")
					temp_i = "0"
				end
				spr:setFlipX(flip_config[temp_i][i])
				spr:setPosition(cc.p(attFlagPoints[i][1], attFlagPoints[i][2]))
				self.ui.m_layerCastle:addChild(spr)
				local spa1 = cc.Spawn:create(cc.FadeTo:create(1, 220), cc.ScaleTo:create(1, 1.1))
				local spa2 = cc.Spawn:create(cc.FadeTo:create(1, 150), cc.ScaleTo:create(1, 1))
				local seq = cc.Sequence:create(spa1, spa2)
				spr:runAction(cc.RepeatForever:create(seq))
			end
		end

		self:addEnemyCloud()
	end

end

-- 添加遮挡敌方部队的云
function AllianceDuelBattleFieldMapNode:addEnemyCloud()
	self.ui.m_layerEnemyCloud:removeAllChildren()
	self.ui.m_layerEnemyCloud:setVisible(true)
	local posCenter = cc.p(self.ui.m_layerEnemyCloud:getContentSize().width/2, self.ui.m_layerEnemyCloud:getContentSize().height/2 + 200)
	local json = "alliance_duel_detect_cloud.json"
	local atlas = "sk_alliance_duel_detect_cloud.atlas"
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local jsonFile = rootPath .. json
	local atlasFile = rootPath .. atlas
	if cc.FileUtils:getInstance():isFileExist(jsonFile) and cc.FileUtils:getInstance():isFileExist(atlasFile) then
		self.m_detectAnimationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
		if self.m_detectAnimationObj then
			self.m_detectAnimationObj:setToSetupPose()
			self.m_detectAnimationObj:setPosition(posCenter)
			self.m_detectAnimationObj:setScaleY(1.5)
			self.ui.m_layerEnemyCloud:addChild(self.m_detectAnimationObj)
		end
	end
end

-- 显示云动画
function AllianceDuelBattleFieldMapNode:showCloudAni()
	self.ui.m_layerCloudAni:removeAllChildren()
    self.ui.m_layerCloudAni:setVisible(true)
	local json = "alliance_duel_cloud.json"
	local atlas = "sk_alliance_duel_cloud.atlas"
	local animationName = "animation"  
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local jsonFile = rootPath .. json
	local atlasFile = rootPath .. atlas
	if cc.FileUtils:getInstance():isFileExist(jsonFile) and cc.FileUtils:getInstance():isFileExist(atlasFile) then
		local animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
		if animationObj then
			animationObj:setToSetupPose()
			animationObj:setAnimation(0, animationName, true)
			animationObj:setPosition(320, 1600)
			self.ui.m_layerCloudAni:addChild(animationObj)
		end
	end
end

function AllianceDuelBattleFieldMapNode:onEnter()
	registerScriptObserver(self, self.marchForArena, "AllianceDuel:march")
	registerScriptObserver(self, self.updateNode, "MsgAllianceDuelRefreshPoint")
	registerScriptObserver(self, self.pushUpdate, "MsgAllianceDuelPushRefreshPoint")
	registerScriptObserver(self, self.updateEnemyCastle, "MsgAllianceDuelEnemyArrangeCommand")
	registerScriptObserver(self, self.updateEnemyCastle, "MsgAllianceDuelDetectEnemyArrangeFinish")
end

function AllianceDuelBattleFieldMapNode:onExit()
	unregisterScriptObserver(self, "AllianceDuel:march")
	unregisterScriptObserver(self, "MsgAllianceDuelRefreshPoint")
	unregisterScriptObserver(self, "MsgAllianceDuelPushRefreshPoint")
	unregisterScriptObserver(self, "MsgAllianceDuelEnemyArrangeCommand")
	unregisterScriptObserver(self, "MsgAllianceDuelDetectEnemyArrangeFinish")
end

-- 出征界面返回的部队数据
function AllianceDuelBattleFieldMapNode:marchForArena(param)
	if param then
		local requestData = {}
		requestData.pointIndex = param:valueForKey("pointIndex"):getCString()
		requestData.petDragonUid = param:valueForKey("petDragonUid"):getCString()
		requestData.generalId = param:valueForKey("generalId"):getCString()
		requestData.aormationId = param:valueForKey("aormationId"):getCString()
        requestData.battleBookUuid = param:valueForKey("battleBookUuid"):getCString()
		requestData.soldiers = param:objectForKey("soldiers")

		self.adCtrl:requestData(self.adCtrl:getMsgStr("occupy"), requestData)
	end
end

-- push消息过来的刷新
function AllianceDuelBattleFieldMapNode:pushUpdate(params)
	local tbl = dictToLuaTable(params)
	tbl.push = 1 -- 特殊标记，推送过来的信息，先不更新自己的城堡，因为有段动画要走
	self:refreshPoints(tbl)
end

-- 刷新点信息，包含初始化界面进来的和在地图上进行操作返回的数据，两组数据结构不一致
-- 在准备期和模拟战斗期更新用
function AllianceDuelBattleFieldMapNode:updateNode(params)
	local tbl = dictToLuaTable(params)
	self:refreshPoints(tbl)
end

function AllianceDuelBattleFieldMapNode:refreshPoints(tbl)
	dump(tbl, "AllianceDuelBattleFieldMapNode:refreshPoints", 10)
	if tbl.arrange then -- 布阵期和战斗模拟期用服务器初始化数据
		-- 先清空
		if tbl.push == 1 then
			for i=1, 3 do
				for j=1, 8 do
					local node = self.ui.m_layerCastle:getChildByName("point_" .. i .. "_" .. j)
					self:setNodeInfo(node, {name="",uid=""})
				end
			end
		end
		
		for k, v in pairs (tbl.arrange) do
			v.push = tbl.push or 0
			self:setNodeInfo(self:getNodeByIndex(v.pIndex, 8), v)
		end
	else -- 其他是客户端操作返回的数据刷点
		self:createFatelArmyAni(tbl)
	end	
end

-- 操作部队时
function AllianceDuelBattleFieldMapNode:createFatelArmyAni(tbl)
	local posConfig = {
		retreat = {
			startIndex=tbl.pointIndex,
			endIndex = -1
		},
		remove = {
			startIndex=tbl.pointIndex,
			endIndex = -1
		},
		occupy = {
			startIndex=-1,
			endIndex = tbl.pointIndex
		},
		move = {
			startIndex=self.adCtrl:getOccupyIndex(),
			endIndex = tbl.pointIndex
		},
	}
	local startPos = cc.p(0, 0)
	local endPos = cc.p(0, 0)
	if posConfig[tbl.opType].startIndex == -1 then
		startPos = cc.p(self.cityPoints[1][1], self.cityPoints[1][2])
	else
		startPos = self:getPosByIndex(posConfig[tbl.opType].startIndex, 8)
	end
	if posConfig[tbl.opType].endIndex == -1 then
		endPos = cc.p(self.cityPoints[1][1], self.cityPoints[1][2])
	else
		endPos = self:getPosByIndex(posConfig[tbl.opType].endIndex, 8)
	end

	local marchAnima = Drequire("game.AllianceDuel.AllianceDuelMarchArmyNode"):create({
		startPos = startPos,
		endPos = endPos,
		startDelay = 0.5,
		endDelay = 0,
		marchTime = 4,
		attTime = 0,
		cb1 = function() 
			
		end,
		cb2 = function (  )
			self:refreshCastleInfo(tbl) -- 行军到了刷新信息
		end
	})
	self.ui.m_layerAni:addChild(marchAnima)
	marchAnima:showAttackAnima()
	self:postMsgToCastle("0")
end

-- 操作的行军部队未到时，不能继续下一次的操作
function AllianceDuelBattleFieldMapNode:postMsgToCastle(type)
	local dictInfo = CCDictionary:create()
    dictInfo:setObject(CCString:create(type), "can_op_castle")
	CCSafeNotificationCenter:postNotification("MsgOpCastle", dictInfo)
end

-- 操作部队后更新要塞信息
function AllianceDuelBattleFieldMapNode:refreshCastleInfo(tbl)
	self:postMsgToCastle("1")
	if tbl.opType == "retreat" or tbl.opType == "remove" then
		self:setNodeInfo(self:getNodeByIndex(tbl.pointIndex, 8), {oname="",uid=""})
		if tbl.opType == "retreat" then
			self.adCtrl:setOccupyIndex(-1)
		end
	elseif tbl.opType == "occupy" then
		self:setNodeInfo(self:getNodeByIndex(tbl.pointIndex, 8), 
		   {
			   oname=GlobalData:call("getPlayerInfo"):getProperty("name"),
			   uid=utils.getSelfUid()
			}
		)
	elseif tbl.opType == "move" then
		local index = self.adCtrl:getOccupyIndex()
		if index >=0 then -- 原来占有的清除
			self.adCtrl:setOccupyIndex(-1)
			self:setNodeInfo(self:getNodeByIndex(index, 8), {oname="",uid=""})
		end
		self:setNodeInfo(self:getNodeByIndex(tbl.pointIndex, 8), 
		   {
			   oname=GlobalData:call("getPlayerInfo"):getProperty("name"),
			   uid=utils.getSelfUid()
			}
		)
	end
end

-- 获取要塞node，布阵期是3*8的矩阵，之后的时期都是3*16的矩阵，服务器下发的pIndex从0开始
-- isEnemy=true布阵期敌方
function AllianceDuelBattleFieldMapNode:getNodeByIndex(pointIndex, baseNum, isEnemy)
	local index = atoi(pointIndex)
	local x = math.floor(index / baseNum) + 1
	local y = index % baseNum + 1
	if isEnemy == true then
		y = 16 - y + 1
	end
	local node = self.ui.m_layerCastle:getChildByName("point_" .. x .. "_" .. y)
	return node
end

-- 设置要塞占领者
function AllianceDuelBattleFieldMapNode:setNodeInfo(node, info)
	if node then
		node:setOccupyInfo(info)
	end
end

-- 占领过程中实时更改要塞的旗帜
function AllianceDuelBattleFieldMapNode:changeOccupyFlag(node, type)
	if node then
		node:changeOccupyFlag(type)
	end
end

-- 战斗期和回放期的要塞点信息设置
function AllianceDuelBattleFieldMapNode:setFightCastleInfo(tbl)
	if not tbl.event or tbl.event == "" 
	  or not tbl.begin or tbl.begin == "" 
	  or not tbl.record or tbl.record == ""then
		return
	end

	self.m_side = tbl.myside or "0"
	self.m_battleStart = (tonumber(tbl.start) or 0) / 1000
	self.m_inBattleTime = WorldController:call("getInstance"):call("getTime") / 1000
	self.m_marchTime, self.m_attTime = self.adCtrl:getBattleConfigTime()
	
	self.m_recordTbl = utils.jsonDecode(tbl.record or "") or {} -- 战斗信息对比
	self.m_beginTbl = utils.jsonDecode(tbl.begin or "") or {} -- 初始化要塞信息表
	local eventTbl = utils.jsonDecode(tbl.event or "") or {} -- 战斗结果
	self.m_isBattleAniEnd = false
	-- dump(eventTbl, "eventTbleventTbl", 10)
	-- dump(self.m_beginTbl, "beginTblbeginTbl", 10)
	
	self.m_battleList = {line1={}, line2={}, line3={}} -- 三路战斗信息，平行进行，互不影响
	self.m_info_side = {} -- 城堡信息，实时更新
	self.repeatWinTimes = {
		{0, 0, 0}, -- 己方三路连胜次数
		{0, 0, 0}, -- 对方三路连胜次数   
	}
	
	for i=1, #eventTbl do
		local v = eventTbl[i]
		-- 战斗开始0,此路占空城1,此路获胜2,此路失败3,战斗结束4
		if v.t == 1 or v.t == 2 or v.t == 3 then 
			-- 根据p1的index判断是哪一路的战斗
			if v.p1 then
				local line_index = math.floor(v.p1 / 16) + 1
				table.insert(self.m_battleList["line" .. line_index], #self.m_battleList["line" .. line_index] +1 ,v )
			end
		end
	end

	for k, v in pairs(self.m_beginTbl) do
		local nowIndex = self:getPindexBySide(v.pIndex)
		self:setNodeInfo(self:getNodeByIndex(nowIndex, 16), v)
	end

	for k, v in pairs(self.m_battleList) do
		if #v > 0 then
			self:showBattleAni(v)
		end
	end
	
	-- dump(self.m_battleList, "self.m_battleListself.m_battleList", 10)

end

-- 服务器下根据side来下发pIndex(0-47),side=0在左边，side=1在右边，构成3*16矩阵，客户端这边要根据
-- 自己联盟所在side来调整这个pIndex
function AllianceDuelBattleFieldMapNode:getPindexBySide(pIndex)
	local nowIndex = pIndex 
	if self.m_side == "1" then -- 自己盟在位置1，需要转换
		nowIndex = (15 - pIndex%16) + math.floor(pIndex/16) * 16
	end
	return nowIndex
end

function AllianceDuelBattleFieldMapNode:getPosByIndex(pIndex, baseNum)
	local nowIndex = self:getPindexBySide(pIndex)
	local x = math.floor(nowIndex / baseNum) + 1
	local y = nowIndex % baseNum + 1
	local pos = ccp(self.castlePoints[x][y][1], self.castlePoints[x][y][2])
	return pos
end

function AllianceDuelBattleFieldMapNode:showBattleAni(battleList)
	local round = 1 -- 回合数
	local isGetData = false
	self:createBattleAni(battleList, round, isGetData)
end

function AllianceDuelBattleFieldMapNode:createBattleAni(battleList, round, isGetData)
	if round > #battleList then 
		-- 最终更新数据
		if self.m_isBattleAniEnd == false then
			self.m_isBattleAniEnd = true
			local v = battleList[#battleList]
			local dictInfo = CCDictionary:create()
			dictInfo:setObject(CCInteger:create(v.st), "st")
			CCSafeNotificationCenter:postNotification("MsgAllianceDuelUpdateVsInfoInFight", dictInfo)
		end
		return 
	end
	local v = battleList[round]
	-- dump(v, "AllianceDuelBattleFieldMapNode:createBattleAni", 10)
	-- 战斗期才显示实时战斗的情况
	if self.m_params.battlePeriod == self.adCtrl.m_battlePeriod.fight and isGetData == false then
		if self.m_inBattleTime >  self.m_battleStart + v.st/1000 then
			self:changeCastleInfo(v)
			round = round + 1
			self:createBattleAni(battleList, round, false)
		else
			-- -- 延迟多久后更新数据，然后开始播放动画
			-- local timeDelay = self.m_battleStart + v.st/1000 - self.m_inBattleTime
			-- self:runAction(utils.getDelayAction(timeDelay,function (  )
			-- 	self:changeCastleInfo(v)
			-- 	round = round + 1
			-- 	self:createBattleAni(battleList, round, true)
			-- end))

			-- 更新 vs 信息
			if round > 1 then
				local dictInfo = CCDictionary:create()
				dictInfo:setObject(CCInteger:create(battleList[round-1].st), "st")
				CCSafeNotificationCenter:postNotification("MsgAllianceDuelUpdateVsInfoInFight", dictInfo)
			end
			
			-- 不延迟，直接开始 
			self:createBattleAni(battleList, round, true)
		end
	else
		local startPos = self:getPosByIndex(v.p1, 16) -- 攻击者的pIndex
		local endPos = ccp(0,0)
		local nodeInAtt = nil
		local marchLineColor = cc.c3b(0,191,255) -- 蓝色行军线颜色
		if self:getOccupyType(v) == 2 then 
			marchLineColor = cc.c3b(220,20,60) -- 红色
		end
		-- p1,p2要转换一下
		if v.p2 then -- 防守者的pIndex
			endPos = self:getPosByIndex(v.p2, 16)
			nodeInAtt = self:getNodeByIndex(self:getPindexBySide(v.p2), 16)
		else
			local nowP1 = self:getPindexBySide(v.p1)
			if nowP1 % 16 == 0 then
				endPos = ccp(self.cityPoints[1][1], self.cityPoints[1][2]) 
				nodeInAtt = self.ui.m_layerCastle:getChildByName("city_1_1")
			else
				endPos = ccp(self.cityPoints[2][1], self.cityPoints[2][2]) 
				nodeInAtt = self.ui.m_layerCastle:getChildByName("city_2_2")
				
			end
		end

		local marchLen = 1
		if v.p2 and v.p1 then
			marchLen = math.abs(v.p2 - v.p1)
		end

		local totalMarchTime = self.m_marchTime * marchLen 
		local totalAttTime = self.m_attTime 
		local totalEndDelay = self.m_attTime 

		-- 占领空城的时候没有战斗时间
		if not v.u2 or v.u2 == "" then
			totalAttTime = 0
			totalEndDelay = 0
		end

		-- 行军经过的点集
		local marchPosArr = self:findMarchPosArr(v.p1, v.p2)
		-- 连胜次数
		local repeatWinTimes = self:getWinRepeatedlyTimes(v)
		
		local marchAnima = Drequire("game.AllianceDuel.AllianceDuelMarchArmyNode"):create({
			startPos = startPos,
			endPos = endPos,
			marchPosArr = marchPosArr,
			startDelay = 0.5,
			endDelay = totalEndDelay,
			marchTime = totalMarchTime,
			attTime = totalAttTime,
			color = marchLineColor,
			speed = self.m_battleAniSpeed,
			repeatWinTimes = repeatWinTimes,
			cb1 = function() 
				if nodeInAtt then
					nodeInAtt:delayShowAni()
				end
			end,
			cb2 = function ()
				nodeInAtt:setCityParticleAni(false)
				self:changeCastleInfo(v, true)

				-- 更新 vs 信息
				local dictInfo = CCDictionary:create()
				dictInfo:setObject(CCInteger:create(v.st), "st")
				CCSafeNotificationCenter:postNotification("MsgAllianceDuelUpdateVsInfoInFight", dictInfo)

				round = round + 1
				self:createBattleAni(battleList, round, true)
			end
		})

		self.ui.m_layerAni:addChild(marchAnima)
		marchAnima:showAttackAnimaNew()
	end
end

-- 更改地图上的占领信息
function AllianceDuelBattleFieldMapNode:changeCastleInfo(v, showResult)
	-- 战斗开始0,此路占空城1,此路获胜2,此路失败3,战斗结束4
	if v.t == 1 or v.t == 2 then -- 此路占空城1,此路获胜2
		-- p1空城
		local nowP1 = self:getPindexBySide(v.p1)
		local nodeP1 = self:getNodeByIndex(nowP1, 16)
		self:setNodeInfo(nodeP1, {oname="",uid=""})
		-- p2占领
		if v.p2 then
			local nowP2 = self:getPindexBySide(v.p2)
			local nodeP2 = self:getNodeByIndex(nowP2, 16)
			self:setNodeInfo(nodeP2, {
				oname=self:getUserNameByUid(v.u1),
				uid=v.u1
			})
			self:changeOccupyFlag(nodeP2, self:getOccupyType(v))
			if showResult then
				nodeP2:showResultLabel(v);
			end
		end
	elseif v.t == 3 then -- 此路失败3，攻击者城堡信息消失
		-- p1空城
		local nowP1 = self:getPindexBySide(v.p1)
		local nodeP1 = self:getNodeByIndex(nowP1, 16)
		self:setNodeInfo(nodeP1, {oname="",uid=""})

		if v.p2 then
			local nowP2 = self:getPindexBySide(v.p2)
			local nodeP2 = self:getNodeByIndex(nowP2, 16)
			if showResult then
				nodeP2:showResultLabel(v)
			end
		end
	end
	self:setWinRepeatedlyTimes(v)
end

-- 获取当前占领者的名字
function AllianceDuelBattleFieldMapNode:getUserNameByUid(uid)
	local name = ""
	for i=1, #self.m_beginTbl do
		local v = self.m_beginTbl[i]
		if uid and v.uid == uid then
			name = utils.jsonDecode(v.name).name
		end
	end
	return name
end

-- 获取当前占领者的旗帜类型
function AllianceDuelBattleFieldMapNode:getOccupyType(info)
	local type = 1
	for i=1, #self.m_beginTbl do
		local v = self.m_beginTbl[i]
		if v.uid == info.u1 then
			if v.side == tonumber(self.m_side) then
				type = 1
			else
				type = 2
			end
		end
	end
	return type
end

-- 设置动画加速比例
function AllianceDuelBattleFieldMapNode:setAniSpeed(speed)
	self.m_battleAniSpeed = tonumber(speed) or 1-- 动画几倍速度
end

-- 查找行军路线经过的点
function AllianceDuelBattleFieldMapNode:findMarchPosArr(p1, p2)
	-- p1:攻击者index  p2:防守者index，p2不存在的时候说明攻击到城堡了
	-- 根据起始点和终结点的坐标查找所有行军经过的点集
	local posArr = {} -- 行军经过的点集
	local startPos = self:getPosByIndex(p1, 16) -- 攻击者的pIndex
	-- 先将p1和p2转换下
	local nowP1 = self:getPindexBySide(p1)
	local s_x = math.floor(nowP1 / 16) + 1
	local s_y = nowP1 % 16 + 1

	local endPos = cc.p(0, 0)
	local passPosArr = self.adCtrl.m_linePoints[s_x] -- 某一路的点集

	if p2 then 
		local nowP2 = self:getPindexBySide(p2)
		local e_y = nowP2 % 16 + 1
		endPos = self:getPosByIndex(p2, 16)
		if s_y < e_y then -- 地图从下往上，顺序查找
			posArr = self:searchPosArr(startPos, endPos, 1, passPosArr)
		elseif s_y > e_y then -- 地图从上往下，逆序查找
			posArr = self:searchPosArr(startPos, endPos, 2, passPosArr)
		end
	else
		if nowP1 % 16 == 0 then 
			endPos = ccp(self.cityPoints[1][1], self.cityPoints[1][2]) -- 下方城堡
			posArr = self:searchPosArr(startPos, endPos, 2, passPosArr)
		else
			endPos = ccp(self.cityPoints[2][1], self.cityPoints[2][2]) -- 上方城堡
			posArr = self:searchPosArr(startPos, endPos, 1, passPosArr)
		end
	end

	-- dump(passPosArr, "passPosArrpassPosArrpassPosArr", 10)
	-- dump(posArr, "posArrposArrposArrposArrposArr", 10)
	return posArr
end

-- 查找点集
function AllianceDuelBattleFieldMapNode:searchPosArr(startPos, endPos, order, allPosArr)
	local posArr = {}
	local temp_arr = {}
	for k, v in pairs(allPosArr) do
		table.insert(temp_arr, #temp_arr+1, v)
	end

	if order == 1 then -- 正序
		table.sort( temp_arr, function(a, b) return tonumber(a.id) < tonumber(b.id) end )
	else
		table.sort( temp_arr, function(a, b) return tonumber(a.id) > tonumber(b.id) end )
	end
	
	local is_end = false
	local is_begin = false
	for i=1, #temp_arr do
		local one_data = temp_arr[i]
		if is_begin == true and is_end == false then
			table.insert(posArr, #posArr+1, one_data)
		end

		if tonumber(one_data.x) == startPos.x 
			and tonumber(one_data.y) == startPos.y then
				is_begin = true
				table.insert(posArr, #posArr+1, one_data)
		end

		if tonumber(one_data.x) == endPos.x 
			and tonumber(one_data.y) == endPos.y then
				is_end = true
		end
	end
	return posArr
end

-- 设置三路连胜场次信息
function AllianceDuelBattleFieldMapNode:setWinRepeatedlyTimes(info)
	
	if info then
		local type = self:getOccupyType(info) -- 1:己方攻击，2:对方攻击
		local nowP1 = self:getPindexBySide(info.p1)
		local row = math.floor(nowP1 / 16) + 1 -- 哪一路
		if info.t == 2 and info.u2 ~= "" then  -- 攻击人胜利，增加连胜次数，攻击空堡垒不算
			self.repeatWinTimes[type][row] = self.repeatWinTimes[type][row] + 1
		elseif info.t == 3 then -- 攻击失败，连胜次数置0
			self.repeatWinTimes[type][row] = 0
		end 
	end
end

function AllianceDuelBattleFieldMapNode:getWinRepeatedlyTimes(info)
	local winRepeatedlyTimes = 0
	if info then
		local type = self:getOccupyType(info) -- 1:己方攻击，2:对方攻击
		local nowP1 = self:getPindexBySide(info.p1)
		local row = math.floor(nowP1 / 16) + 1 -- 哪一路
		winRepeatedlyTimes = self.repeatWinTimes[type][row]
	end
	return winRepeatedlyTimes
end

-- 侦查敌方城堡
function AllianceDuelBattleFieldMapNode:updateEnemyCastle(params)
	if params then
		local tbl = dictToLuaTable(params)
		if tbl and tbl.arrange then
			self:initEnemyCastle(1)
			for k, v in pairs (tbl.arrange) do
				local node = self:getNodeByIndex(v.pIndex, 8, true)
				v.isEnemy = 1
				self:setNodeInfo(node, v)
			end
			self:playDetectBeginAni(true)
		end
	else
		self:initEnemyCastle(0)
		self:playDetectBeginAni(false)
	end
end

function AllianceDuelBattleFieldMapNode:initEnemyCastle(isEnemy)
	for i=1, 3 do
		for j=9, 16 do
			local node = self.ui.m_layerCastle:getChildByName(string.format("point_%d_%d", i, j))
			self:setNodeInfo(node, {name="",uid="", isEnemy=isEnemy})
		end
	end
end

-- 播放侦查动画
function AllianceDuelBattleFieldMapNode:playDetectBeginAni(hideCloud)
	if self.m_detectAnimationObj then
		self.ui.m_layerEnemyCloud:setVisible(true)
		local function animationCallBack( event )
			if  event ~= nil and  event.animation == "sankai" then
				 if event.type == "complete" then
					if hideCloud then 
						CCSafeNotificationCenter:postNotification("MsgAllianceDuelAfterDetectAni")
					else
					end
				 end
			end   
		end 
		self.m_detectAnimationObj:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
		if hideCloud then 
			self.m_detectAnimationObj:setAnimation(0, "sankai", false)
		else
			self.m_detectAnimationObj:setTimeScale(-2)
			self.m_detectAnimationObj:setAnimation(0, "sankai", false)
		end
	end
end

return AllianceDuelBattleFieldMapNode
