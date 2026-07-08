local ActBossAssemblyController = class("ActBossAssemblyController")

local _instance = nil
function ActBossAssemblyController.getInstance()
	if _instance == nil then
		_instance = ActBossAssemblyController.new()
	end
	return _instance
end

function ActBossAssemblyController:purge()
	_instance = nil
end

function ActBossAssemblyController:ctor()
	self.m_endTime = 0 -- 结束时间
	self.m_allSoldiers = 0 -- 全兵状态 1
	self.m_noOnlineJoin = 0 -- 仅离线加入 1
	self.m_rank = 0 -- 排队顺序
	self.m_saveResult = true -- 保存是否成功
	self.m_rewardCount = 0 -- 奖励已领取次数
	self.m_rewardCountSummon = 0 -- 召唤集结怪物领取次数
end

----------------------------cfg start------------------------------------

----------------------------cfg end--------------------------------------

----------------------------cmd start------------------------------------
-- 请求自动集结数据
function ActBossAssemblyController:reqData()
    utils.requestServer('autoJoinTeam.data', {}, nil, function ( tbl ,params )
        self:parseData(tbl)
        CCSafeNotificationCenter:postNotification("ACTBOSSASSEMBLY_GETDATA_BACK", params)
    end)
end
-- 保存自动集结设置
-- startJoin	int	开启 1
-- allSoldiers	int	全兵状态 1
-- noOnlineJoin	int	紧离线加入 1
-- flag			int 开启权限 0都不选 1 狮鹫 2召唤 3召唤和狮鹫 就是位移操作
function ActBossAssemblyController:reqOpenOrStopAuto(startJoin,allSoldiers,noOnlineJoin, flag)
	local info = {{"startJoin", CCInteger:create(atoi(startJoin))}, {"allSoldiers", CCInteger:create(atoi(allSoldiers))}
	,{"noOnlineJoin", CCInteger:create(atoi(noOnlineJoin))}, {"flag", CCInteger:create(atoi(flag))}}
    utils.requestServer('autoJoinTeam.saveAutoJoin', info, nil, function ( tbl ,params )
		if tbl.endTime then
			self.saveResult = atoi(tbl.endTime) > 0 and true or false
		end
		if self.saveResult then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("53152823"))
		else
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("53152824"))
		end
		self:parseData(tbl)
		local dict = CCDictionary:create()
		dict:setObject(CCString:create(self.m_endTime), "endTime")
		postNotification("msg_update_auto_Assembly_state_lua",dict)
        CCSafeNotificationCenter:postNotification("ACTBOSSASSEMBLY_SAVEDATA_BACK", params)

		if flag == 0 then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("53142920"))
		end
    end)
end
----------------------------cmd end--------------------------------------
function ActBossAssemblyController:parseData(data)
	if data.endTime then
		self.m_endTime = atoi(data.endTime)
	end
	if data.allSoldiers then
		self.m_allSoldiers = atoi(data.allSoldiers)
	end
	if data.noOnlineJoin then
		self.m_noOnlineJoin = atoi(data.noOnlineJoin)
	end
	if data.rank then
		self.m_rank = data.rank
	end
	if data.rewardCount then
		self.m_rewardCount = data.rewardCount
	end
	if data.rewardCountSummon then
		self.m_rewardCountSummon = data.rewardCountSummon
	end
	if data.flag then
		self.m_flag = tonumber(data.flag)
	end
end

return ActBossAssemblyController
