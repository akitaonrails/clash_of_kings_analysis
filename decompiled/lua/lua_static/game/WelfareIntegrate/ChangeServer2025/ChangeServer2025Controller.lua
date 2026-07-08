local ChangeServer2025Controller = class("ChangeServer2025Controller")

local _instance = nil
function ChangeServer2025Controller.getInstance()
	if _instance == nil then
		_instance = ChangeServer2025Controller.new()
	end
	return _instance
end

function ChangeServer2025Controller:purge()
	_instance = nil
end

function ChangeServer2025Controller:ctor()
	self.activityId = "57756"
	self.m_phase = 1 -- 当前阶段
	self.m_phaseStartTime = 0 -- 当前阶段开始时间
	self.m_phaseEndTime = 0 -- 当前阶段结束时间
	self.m_rankInfo = {} -- Top100排行榜
    self.m_myRankInfo = {} -- Top100我的排名信息
	self.m_inviteList = {} -- 邀请列表
	self.m_isTop100 = false -- 该玩家是否为Top100
	self.m_top100Cost = 0 -- Top100报名费用
	self.m_searchList = {} -- 搜索结果
	self.m_isInCdTime = false -- 是否在冷却时间
	self.m_beInvited = false -- 是否被邀请
	self.m_itemCostCfg = nil -- 消耗界面配置
	self.m_vipTransferOpen = false -- 特权转服是否开启
	self.m_myRanking = -1 -- 我的排名
	self.m_inviteNum = 0 -- 国王邀请数量
	self.m_inviteLimit = 0 -- 国王邀请上限
	self.myPersonalRating = 0 -- 个人评分值
	self.avgPersonalRating = 0 -- 评分基准值
	self.m_allServerLimit = {} -- 所有服务器限制转入人数
	self.m_kingRankInfo = {} -- 王国排行榜数据

	--转服期报名
	self.applySt = -1 --开始报名时间
	self.applyEt = -1 --结束报名时间
	self.applyCt = -1 --资格确认时间
	self.applyServer = 0 --所报名服务器
	self.applyState = 0 --0未报名 1报名中 2报名成功 3无需报名
	self.applyLimit = -1 --所报服务器p6限制数
	self.applyCd = -1 --下次可申请时间戳
	self.power = -1 --玩家排行依据战力
	self.flyEndTime = 0 --转服结束时间
	self.enrollInfo = {} -- 报名费
	self.m_remainingNum = 0 -- 剩余的补偿名额
end

-- 必须实现的函数，按钮显示
function ChangeServer2025Controller:checkOpen()
    if isCrossServerNow() then return false end
    if not CCCommonUtilsForLua:isFunOpenByKey("server_transfer_2025") then 
        return false
    end
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function ChangeServer2025Controller:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function ChangeServer2025Controller:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025View"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function ChangeServer2025Controller:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function ChangeServer2025Controller:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "ChangeServer2025_face")
    local icon = "ChangeServer2025_icon_11.png"
	local scale = 0.9
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function ChangeServer2025Controller:getRedDotNum()
    if not self:checkOpen() then
        return 0
    end
    -- if not self.isRequest then
    --     self.isRequest = true
    --     self:reqInvitedList()
    --     return 0
    -- end
    
    local count = 0
    -- if count == 0 then
    --     count = self:checkRedPoint() and 1 or 0
    -- end
    return count
end

----------------------------cfg start------------------------------------
-- 道具消耗界面配置
function ChangeServer2025Controller:getChangeSreverCostCfg()
	if not self.m_itemCostCfg then
		local data = {}
        local m_itemCostCfg = luaXmlController:getGroupByKey('transfer_cost')
		for _, v in pairs(m_itemCostCfg) do
			table.insert(data, v)
		end
		table.sort( data, function (a, b)
			return atoi(a.id) < atoi(b.id)
		end)
		self.m_itemCostCfg = data
    end
    return self.m_itemCostCfg
end

----------------------------cfg end--------------------------------------

----------------------------cmd start------------------------------------
-- 请求飞区数据
function ChangeServer2025Controller:reqData()
    utils.requestServer('transfer.info', {}, nil, function ( tbl ,params )
        self:parseData(tbl)
        CCSafeNotificationCenter:postNotification("GET_CHANGESERVER2025_DATA_BACK", params)
    end)
end
-- 请求飞区Top100排行数据
function ChangeServer2025Controller:reqTop100RankData(pageNum)
    utils.requestServer('server_transfer_invite.top100', {}, nil, function ( tbl ,params )
        self:parseTop100RankData(tbl)
        CCSafeNotificationCenter:postNotification("GET_CHANGESERVER2025_RANKTOP100DATA_BACK", params)
    end)
end

-- 请求飞区王国排行数据
function ChangeServer2025Controller:reqKingRankData(pageNum)
	local params = {{"page",CCInteger:create(pageNum)}} --从0开始请求
    utils.requestServer('transfer.getKingRank', params, nil, function ( tbl )
        self:parseKingRankData(tbl)
        CCSafeNotificationCenter:postNotification("GET_CHANGESERVER2025_RANKKINGDATA_BACK")
    end)
end

-- 请求所有服务器转入限制人数
function ChangeServer2025Controller:reqAllServerLimit()
	utils.requestServer('transfer.hotServer', {}, nil, function ( tbl ,params )
		self:parseAllServerLimit(tbl)
		CCSafeNotificationCenter:postNotification("GET_CHANGESERVER2025_ALLSERVERLIMIT_BACK", params)
	end)
end
-- 请求所选服务器需要的转服道具数量
function ChangeServer2025Controller:reqServerItemNum(serverId)
    local info = {{"serverId", CCInteger:create(atoi(serverId))}}
    utils.requestServer('transfer.cost', info , nil, function ( tbl ,params )
        CCSafeNotificationCenter:postNotification("GET_CHANGESERVER2025_SERVERITEM_BACK", params)
    end)
end

-- 请求报名
function ChangeServer2025Controller:reqApply(applyServer)
    local info = {{"applyServer", CCInteger:create(atoi(applyServer))}}
    utils.requestServer('transfer.enroll', info , nil, function ( tbl ,params )
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("173350"))
		self:parseData(tbl)
        CCSafeNotificationCenter:postNotification("GET_CHANGESERVER2025_APPLY_BACK", params)
    end)
end

-- 取消报名
function ChangeServer2025Controller:reqApplyCancel(applyServer)
    local info = {}
    utils.requestServer('transfer.cancel', info , nil, function ( tbl ,params )
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("173351"))
		self:parseData(tbl)
        CCSafeNotificationCenter:postNotification("GET_CHANGESERVER2025_APPLYCANCEL_BACK", params)
    end)
end

-- 搜索邀请人
function ChangeServer2025Controller:reqSearchInvitePlayer(serverId,name)
	local info = {{"serverId", CCInteger:create(atoi(serverId))}, {"name", CCString:create(name)}}
	utils.requestServer('server_transfer_invite.search_by_server_username', info , nil, function ( tbl ,params )
		self:parseData(tbl)
		CCSafeNotificationCenter:postNotification("GET_CHANGESERVER2025_INVITE_SEARCH_BACK", params)
	end)
end

-- 查看邀请列表
function ChangeServer2025Controller:reqInviteList()
	local info = {}
	utils.requestServer('server_transfer_invite.invite_list', info , nil, function ( tbl ,params )
		self:parseData(tbl)
		CCSafeNotificationCenter:postNotification("GET_CHANGESERVER2025_INVITE_LIST_BACK", params)
	end)
end

-- 查看收到邀请列表
function ChangeServer2025Controller:reqInvitedList()
	local info = {}
	utils.requestServer('server_transfer_invite.be_invited_list', info , nil, function ( tbl ,params )
		self:parseData(tbl)
		CCSafeNotificationCenter:postNotification("GET_CHANGESERVER2025_INVITED_LIST_BACK", params)
	end)
end

-- 邀请玩家
function ChangeServer2025Controller:reqInvitePlayer(uid)
	local info = {{"uid", CCString:create(uid)}}
	utils.requestServer('server_transfer_invite.invite', info , nil, function ( tbl ,params )
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("115259"))
		-- CCSafeNotificationCenter:postNotification("GET_CHANGESERVER2025_INVITE_BACK", params)
	end)
end

function ChangeServer2025Controller:reqEnrollFeeInfo()
	utils.requestServer("transfer.enrollFeeInfo",nil,nil,function ( tbl )
		self.enrollInfo = tbl
		CCSafeNotificationCenter:postNotification("GET_CHANGESERVER2025_ENROLLFEEINFO_BACK", tbl)
    end)
end

function ChangeServer2025Controller:getEnrollFee()
	utils.requestServer("transfer.getEnrollFee",nil,nil,function ( tbl )
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("620117"))
		self.enrollInfo = tbl
		CCSafeNotificationCenter:postNotification("GET_CHANGESERVER2025_ENROLLFEEINFO_BACK", tbl)
    end)
end


----------------------------cmd end--------------------------------------
function ChangeServer2025Controller:parseData(data)
	if data.stateInfo then
		self.m_phase = atoi(data.stateInfo.state)
		self.m_phaseStartTime = atoi(data.stateInfo.startTime)
		self.m_phaseEndTime = atoi(data.stateInfo.endTime)
	end

	if data.isTop100 then
		self.m_isTop100 = data.isTop100 == "1" and true or false
	end

	if data.applySt then
		self.applySt = atoi(data.applySt)
	end

	if data.applyEt then
		self.applyEt = atoi(data.applyEt)
	end

	if data.applyCt then
		self.applyCt = atoi(data.applyCt)
	end

	if data.applyServer then
		self.applyServer = atoi(data.applyServer)
	end
	-- 申请状态
	-- 0:未报名  1:报名了目标服没返回 2:审批通过 3:无需报名 4:审批失败 5:报名成功没出结果
	if data.applyState then
		self.applyState = atoi(data.applyState)
	end

	if data.applyLimit then
		self.applyLimit = atoi(data.applyLimit)
	end

	if data.applyCd then
		self.applyCd = atoi(data.applyCd)
	end

	if data.power then
		self.power = atoi(data.power)
	end

	if data.endTime then
		self.flyEndTime = atoi(data.endTime)
	end

	if data.array then
        self.m_searchList = data.array -- 搜索列表
    end
	
	if data.inviteArr then
		self.m_inviteList = data.inviteArr -- 邀请列表
	end

	if data.isInCdTime then
		self.m_isInCdTime = data.isInCdTime == "1" and true or false
	end

	if data.beInvited then
		self.m_beInvited = data.beInvited == "1" and true or false
	end

	if data.vipTransferOpen then
		self.m_vipTransferOpen = data.vipTransferOpen == "1" and true or false
	end

	if data.myRank then
		self.m_myRanking = data.myRank
	end

	if data.inviteNum then
		self.m_inviteNum = atoi(data.inviteNum)
	end
	if data.inviteLimit then
		self.m_inviteLimit = atoi(data.inviteLimit)
	end

	if data.myPersonalRating then
		self.m_myPersonalRating = data.myPersonalRating
	end

	if data.avgPersonalRating then
		self.m_avgPersonalRating = data.avgPersonalRating
	end

	if data.remainingNum then
		self.m_remainingNum = atoi(data.remainingNum)
	end
end

function ChangeServer2025Controller:parseTop100RankData(tbl)
	if not tbl.rankMap then
        LuaController:flyHint("", "", getLang("138130"))  -- 138130=暂无记录
        return
    end
	local rankMap = tbl.rankMap
    table.sort(rankMap, function(a,b)
		return atoi(a.rank) < atoi(b.rank)
	end)
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local uid = playerInfo:getProperty("uid")
    for i, v in ipairs(rankMap) do
        if v.uid == uid then
			self.m_myRankInfo = v -- 我的排名数据
            break
        end
    end
	self.m_rankInfo.totalPage = 1
	self.m_rankInfo.rankArray = rankMap
end

function ChangeServer2025Controller:getSelfRankInfo()
	if table.isNilOrEmpty(self.m_myRankInfo) then
        -- TOP100 没有玩家数据
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local usrName = playerInfo:getProperty("name")
		local info_power = playerInfo:call("getTotalPower")
        local info_pic      = playerInfo:getProperty("pic")
        local info_picVer   = playerInfo:getProperty("picVer")
        local info_uid      = playerInfo:getProperty("uid")
        local info_picfraId = playerInfo:getProperty("picfraId")
        local info_rank = getLang("150290")
        info = {name = usrName, power = tonumber(info_power), pic = info_pic, picVer = info_picVer, uid = info_uid, picfraId = info_picfraId, rank = info_rank}
        self.m_myRankInfo = info
    end
    return self.m_myRankInfo
end

function ChangeServer2025Controller:getTop100RankList()
    local rankArray = self.m_rankInfo.rankArray or {}
    return rankArray
end
-- 飞区开启期间，王国排行榜数据不会改变。
function ChangeServer2025Controller:parseKingRankData(tbl)
	local rankMap = self.m_kingRankInfo.list or {}
	if atoi(tbl.page) >= 0 and rankMap[tbl.page] then
		return -- 存过的页数据就不处理了
	end
	local rankArray = self.m_kingRankInfo.rankArray or {}
	rankMap[tbl.page] = tbl.rankInfoList or {} --每一页数据存到map里
	for key, data in pairs(tbl.rankInfoList) do
		table.insert(rankArray, data) -- 把新数据插入数组
	end

	if #rankArray > 0 then
		table.sort(rankArray, function(a,b)
			return atoi(a.rank) < atoi(b.rank)
		end)
	end
	self.m_kingRankInfo.list = rankMap
	self.m_kingRankInfo.totalPage = atoi(tbl.totalPage)
	self.m_kingRankInfo.rankArray = rankArray
	self.m_kingRankInfo.myKingRank = tbl.myRank or 0
end

function ChangeServer2025Controller:getKingRankList()
    local rankArray = self.m_kingRankInfo.rankArray or {}
    return rankArray
end

function ChangeServer2025Controller:parseAllServerLimit(tbl)
	if not tbl.hotServerArr then
		LuaController:flyHint("", "", getLang("138130"))  -- 138130=暂无记录
		return
	end
	self.m_allServerLimit = tbl.hotServerArr
end

-- 获取当前排名所处消耗档位
function ChangeServer2025Controller:getRankCostPos(rank)
	if not self.m_itemCostCfg then
		self:getChangeSreverCostCfg()
	end
	local pos = -1
	for index,value in pairs(self.m_itemCostCfg) do
		if rank >= atoi(value.min_rank) and rank <= atoi(value.max_rank) then
			pos = index
			break
		end
	end
	return pos
end

return ChangeServer2025Controller
