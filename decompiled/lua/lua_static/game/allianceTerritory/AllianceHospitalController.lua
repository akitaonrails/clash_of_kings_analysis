

AllianceHospitalController = class("AllianceHospitalController")

_AllianceHospitalController = _AllianceHospitalController or nil

function AllianceHospitalController.getInstance ()
	if not _AllianceHospitalController then
		_AllianceHospitalController = AllianceHospitalController.new()
	end
	return _AllianceHospitalController
end

function AllianceHospitalController:ctor ()
	MyPrint('AllianceHospitalController:ctor')
	self.hasReceivedData = false

	self.allianceTreatArr = {}
end

function AllianceHospitalController:getCureQueueInfo ()
	local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_ALLIANCE_HOSPITAL)
	if qid ~= QID_MAX then
		local allQueuesInfos = GlobalData:call("shared"):call("allQueuesInfo")
		return allQueuesInfos[qid]
	end
end

function AllianceHospitalController:retrieveTreatList ()
    local treatList = GlobalData:call('shared'):getProperty('allianceTreatList')
    local ret = {}
    for k,v in pairs(treatList) do
    	local treatInfo = {}
    	treatInfo.armyId = v:getProperty('armyId')
    	treatInfo.dead = v:getProperty('dead')
    	if treatInfo.dead > 0 then
	    	treatInfo.heal = v:getProperty('heal')
    		treatInfo.prepareToTreat = v:getProperty('prepareToTreat')
    		table.insert(ret, treatInfo)
    	end
    end
    --dump(ret, 'AllianceHospitalController:retrieveTreatList')
    return ret
end


-- 解雇
function AllianceHospitalController:onFireTreatList(tbl)

	-- tbl = {
	--	"_cok_"      = "859758000177"
	--	"addingTime" = "1523860187"
	--	"hospital" = {
	--	"dead" = "19998"
	--	"id"   = "107002"
	--	}
	--	"infoDic" = {
	--	"id"  = "107002"
	--	"num" = 1
	--	}
	--}

	local hospital = tbl.hospital
	if not hospital then
		return
	end
	--Dprint("@@ onFireTreatList ", hospital.id, hospital.dead)

	local treatList = GlobalData:call('shared'):getProperty('allianceTreatList')
	local ret = {}
	for k,v in pairs(treatList) do
		local treatInfo = {}
		treatInfo.armyId = v:getProperty('armyId')
		treatInfo.dead = v:getProperty('dead')

		if treatInfo.armyId == hospital.id then
			treatInfo.dead = tonumber(hospital.dead)
			v:setProperty("dead", tonumber(hospital.dead))
		end

		if treatInfo.dead > 0 then
			treatInfo.heal = v:getProperty('heal')
			treatInfo.prepareToTreat = v:getProperty('prepareToTreat')
			table.insert(ret, treatInfo)
		end
	end
	dump(ret, 'AllianceHospitalController:retrieveTreatList')
	return ret
end

function AllianceHospitalController:requestData ()
    Drequire("game.allianceTerritory.AllianceHospitalCmd")('info'):send()
    
	-- self:refreshFromData(dict) -- test
end

function AllianceHospitalController:requestHospitalCheckData ()
    Drequire("game.allianceTerritory.AllianceHospitalCmd")('check'):send()
end

function AllianceHospitalController:handlePushTreated (data)
	if not data then
		MyPrint("XYLUA ERROR:AllianceHospitalController:handlePushMessage parse data error")
		return
	end

	local armyCtl = ArmyController:call('getInstance')
    if data.hospital then
        for k,v in pairs(data.hospital) do
            armyCtl:call('refreshAllianceTreat', luaToDict(v))
        end
    end
end

--收到联盟医院全体成员数据刷新ui
--[[
cmdData {
	allianceTreatArr:{  // 所有天的数据
		{
			treat_id,
			claimed, // int 0 未领 1 已领
			target_num, // int 目标数量
			finish_num, // int 已完成数量
		}
		, ...
	}
}
]]
function AllianceHospitalController:refreshFromData (params)
	-- dump(params, 'AllianceHospitalController:refreshFromData')
	self.allianceTreatArr = {}
	self.numWound = 0

	-- test
	-- self.allianceTreatArr = {
	-- 	{
	--		hospital = {
	--			{
	--				dead = '400',
	--				id = '107200'
	--			},
	--			{
	--				dead = '300',
	--				id = '107100'
	--			}
	--		},
	-- 		uid = '1438438668000001',
	--	},
	-- 	{
	--		hospital = {
	--			{
	--				dead = '220',
	--				id = '107000'
	--			}
	--		},
	-- 		uid = '1037641519000838',
	-- }

	-- dump(arr, 'AllianceHospitalController:refreshFromData')

	for k,player in pairs(params.allianceHospital) do
		dump(player, 'AllianceHospitalController:refreshFromData ' .. k)
		local p = { hospital = {}, uid = player.uid, name = player.name, total = 0,
					pic = player.pic, picVer = player.picVer, isOpen = false }
		for k2,troop in pairs(player.hospital) do
			local army = {}
			army.armyId = troop.id
			army.count = tonumber(troop.dead) + tonumber(troop.heal or 0)
			table.insert(p.hospital, army)
			p.total = p.total + army.count
		end
		self.numWound = self.numWound + p.total
		table.insert(self.allianceTreatArr, p)
	end

	if not self.allianceTreatArr then
		MyPrint("XYLUA ERROR:AllianceHospitalView:refreshFromData parse allianceTreatArr error")
		return
	end

	dump(self.allianceTreatArr, "AllianceHospitalView allianceTreatArr")

	self.initialized = true

	CCSafeNotificationCenter:call("postNotification", "AllianceHospitalPopupView:refresh")
end

function AllianceHospitalController:getHospitalCheckInfoFromServer(param)
	local ret = dictToLuaTable(param)
	local hospitalCheck = ret.hospitalContainsNum
	CCSafeNotificationCenter:call("postNotification", "AllianceHospitalPopupView:hospitalCheck",CCString:create(hospitalCheck))
end

function AllianceHospitalController:updateTreatFromRaw (raw, treatId)
	MyPrint('AllianceHospitalController:updateTreatFromRaw', treatId)
	local treat = {}
	treat.treat_id = treatId

	local found = false
	for k, v in pairs(self.allianceTreatArr) do
		if v.treat_id == treat.treat_id then
			self.allianceTreatArr[k] = treat
			found = true
			break
		end
	end
	if not found then
		table.insert(self.allianceTreatArr, treat)
	end
end

function AllianceHospitalController:getDataByTreatId (treatId)
	treatId = tostring(treatId)
	for k, treat in pairs(self.allianceTreatArr) do
		if treat.treat_id == treatId then
			return treat
		end
	end
end

function AllianceHospitalController:cure (treatList)
	-- personal
    Drequire('game.allianceTerritory.AllianceHospitalCmd')('cure', treatList):send()
end

function AllianceHospitalController:onCureRet (params, cmdTreatList)
	dump(cmdTreatList, 'cmdTreatList')
	local armyCtl = ArmyController:call('getInstance')
	for k,treat in pairs(cmdTreatList) do
		treat.dead = tostring(treat.dead - treat.prepareToTreat)
		treat.heal = tostring(treat.prepareToTreat)
        armyCtl:call('refreshAllianceTreat', luaToDict(treat))
	end
    QueueController:call('addQueueInfo', params:objectForKey('queue'))
    params = dictToLuaTable(params)
	dump(params, 'AllianceHospitalController:onCureRet')
    if params.honor then
        local allianceInfo = GlobalData:call('shared'):getProperty('playerInfo'):getProperty('allianceInfo')
        allianceInfo:setProperty('accPoint', params.honor)
    end

    CCSafeNotificationCenter:postNotification('AllianceHospitalTreatPopupView:onCureRet')
end

function AllianceHospitalController:cureFinish (quid)
    Drequire('game.allianceTerritory.AllianceHospitalCmd')('cureFinish', quid):send()
end

function AllianceHospitalController:onCureFinishRet (params)
    CCSafeNotificationCenter:postNotification('AllianceHospitalTreatPopupView:onCureFinishRet')
end

function AllianceHospitalController:cureDirectly (treatList)
    Drequire('game.allianceTerritory.AllianceHospitalCmd')('cureDirectly', {type = 'directly1', treatList = treatList}):send()
end

function AllianceHospitalController:onCureDirectlyRet (params)
	params = dictToLuaTable(params)
	dump(params, 'AllianceHospitalController:onCureDirectlyRet')
	
	local armyCtl = ArmyController:call('getInstance')
	if params.army then
        armyCtl:call('refreshArmyFreeNumByArray', luaToArray(params.army))
    end
    armyCtl:call('setAllianceTreatEndTime', 0)
    if params.hospital then
        for k,v in pairs(params.hospital) do
        	v.heal = 0
            armyCtl:call('refreshAllianceTreat', luaToDict(v))
        end
    end
    if params.gold then
        GlobalData:call('shared'):getProperty('playerInfo'):setProperty('gold', params.gold)
    end
    if params.honor then
        local allianceInfo = GlobalData:call('shared'):getProperty('playerInfo'):getProperty('allianceInfo')
        allianceInfo:setProperty('accPoint', params.honor)
    end

    CCSafeNotificationCenter:postNotification('AllianceHospitalTreatPopupView:onCureRet')
end

function AllianceHospitalController:onUpdateTreat (params)
	local rawData = params.vars
	dump(rawData, 'AllianceHospitalController:onUpdateTreat')
	local treatId
	for k, v in pairs(rawData) do
		if not AllianceHospitalController.isSpecialKey(k) then
			local strs = string.split(k, '_')
			if 3 == #strs then
				treatId = strs[2]
				return
			end
		end
	end
	if not treatId then return end

	self:updateTreatFromRaw(rawData, treatId)

	-- then, send event to UI
    CCSafeNotificationCenter:call("postNotification", "AllianceHospital.update", CCInteger:create(treatId))
end

function AllianceHospitalController:disassemble (uid, point)
	local param = {}
	param.uid = uid
	param.point = point
    Drequire('game.allianceTerritory.AllianceHospitalCmd')('cancel', param):send()
end

