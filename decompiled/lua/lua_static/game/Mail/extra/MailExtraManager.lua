-- @Author: yanwei
-- @Date: 2022-07-19 15:33:23
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-07-19 15:33:23
local MailExtraManager = class('MailExtraManager')
local json = require("CommonLib.dkjson")

-- 图标
local ArmyIcons = {
    'Icon_army_type1',
    'Icon_army_type2',
    'Icon_army_type3',
    'Icon_army_type4',
    'Icon_army_type5',
    'Icon_army_type6',
    'Icon_army_type7',
    'Icon_army_type8',
}

local _instance = nil
function MailExtraManager:getInstance()
    if not _instance then
        _instance = MailExtraManager.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function MailExtraManager:ctor()
    registerScriptObserver(self, self.onMailExtraSql, MAIL_EXTRA_SQL)
    registerScriptObserver(self, self.onMailExtraSnapshotSql, MAIL_EXTRA_SNAPSHOT_SQL)
    self.m_extInfos = {} --缓存
    self.m_extSnapshotInfos = {} --缓存快照信息
    self.m_report_restraint_cfg = nil
    self.m_report_mvpvalue_cfg = nil
    self.m_dealMail = nil --聊天中的mailInfo

    --yanweitest
    -- self:testData()
end

function MailExtraManager:testData()
    self.m_extInfos['8166cc2cd8274ff3b7b4eac319945a4200'] = {
        contents = json.decode(''),
        uid = '8166cc2cd8274ff3b7b4eac319945a4200',
    }
end

function MailExtraManager:purge()
    unregisterScriptObserver(self, MAIL_EXTRA_SQL)
    unregisterScriptObserver(self, MAIL_EXTRA_SNAPSHOT_SQL)
    _instance = nil
end

function MailExtraManager:isGMOpen()
    -- 判断gm
    if self._dataConfig1 == nil then
        --k1 =1表示全服  0或不配表示受GM控制
        self._dataConfig1 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "mail_params", "k1")
        self._dataConfig2 = {}
        if self._dataConfig1 ~= "1" then
            -- k2 "uid;uid" 显示的uid
            local k2 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "mail_params", "k2")
            if not string.isNilOrEmpty(k2) then
                k2 = string.split(k2, ';')
                for i,v in ipairs(k2) do
                    self._dataConfig2[v] = true
                end
            end
        end
    end
    if self._dataConfig1 == '1' then
        return true
    end
    local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    return not not self._dataConfig2[uid]
end

function MailExtraManager:isOpen()
    local open = isFunOpenByKey('new_report')
    return open
end

function MailExtraManager:isMailOpen(mailInfo)
    -- 这封战报是否开启新战报
    local open = self:isOpen()
    if not open then
        return false
    end
    --判断uid
    open = self:isGMOpen()
    if not open then
        return false
    end
    -- 判断版本号
    if mailInfo and mailInfo:getProperty('newReportVersion')=="0.0.1" then
        open = true
    end
    self.m_dealMail = mailInfo
    return open
end

function MailExtraManager:initRestraintCfg()
    if self.m_report_restraint_cfg then
        return self.m_report_restraint_cfg
    end
    self.m_report_restraint_cfg = {}
    local xmlData = luaXmlController:getGroupByKey("luaxml_report_restraint")
    for k,v in pairs(xmlData) do
        local key = ''
        if v.soldier1 and v.soldier2 then
            key = v.soldier1..'_'..v.soldier2
        elseif v.army1 and v.army2 then
            key = v.army1..'_'..v.army2
        end
        self.m_report_restraint_cfg[key] = v
    end
end

function MailExtraManager:getRestraintBySoldierId(id1, id2)
    -- 获取俩个士兵id的克制关系 1克制 0被克制
    self:initRestraintCfg()
    local key = id1..'_'..id2
    local cfg = self.m_report_restraint_cfg[key]
    if not cfg then
        local arm1 = CCCommonUtilsForLua:getPropByIdGroup('arms', id1, "arm")
        local arm2 = CCCommonUtilsForLua:getPropByIdGroup('arms', id2, "arm")
        key = arm1..'_'..arm2
        cfg = self.m_report_restraint_cfg[key]
    end
    if cfg then
        return cfg.type
    end
    return ''
end

function MailExtraManager:initMvpvalueCfg()
    if self.m_report_mvpvalue_cfg then
        return self.m_report_mvpvalue_cfg
    end
    self.m_report_mvpvalue_cfg = {}
    local xmlData = luaXmlController:getGroupByKey("luaxml_report_mvpvalue")
    for k,v in pairs(xmlData) do
        self.m_report_mvpvalue_cfg[v.army] = self.m_report_mvpvalue_cfg[v.army] or {}
        table.insert(self.m_report_mvpvalue_cfg[v.army], v)
    end
end

function MailExtraManager:getMvpvalueCfgByArmy(army)
    -- 根据army 1234步骑弓车 获取 lordDetailsId
    army = tostring(army)
    self:initMvpvalueCfg()
    local cfg = self.m_report_mvpvalue_cfg[army] or {}
    return cfg
end

function MailExtraManager:getExtraInfo(uid, callback, tableType)
    tableType = tableType or '0'
    -- 获取邮件额外信息 
    if tableType == '0' then
        self.m_mailExtraCallback = callback
    else
        self.m_mailExtraSnapshotCallback = callback
    end
    -- 取缓存 
    if tableType == '0' then
        if self.m_extInfos[uid] then
            self:dealGetExtraInfoCallBack(self.m_extInfos[uid])
            return
        end
    else
        if self.m_extSnapshotInfos[uid] then
            self:dealGetExtraSnapshotInfoCallBack(self.m_extSnapshotInfos[uid])
            return
        end
    end
    local params = {
        type = 0,
        uid = uid
    }
    self:doMailExtraAction(params, tableType)
end

function MailExtraManager:dealGetExtraInfoCallBack(extInfo)
    -- 获取到邮件额外信息
    local uid = extInfo.uid
    extInfo = extInfo or self.m_extInfos[uid]
    if self.m_mailExtraCallback then
        self.m_mailExtraCallback(extInfo)
    end
    gNotifierCenter:trigger(Events.MailExtraGetExtraInfo, extInfo)
end

function MailExtraManager:dealGetExtraSnapshotInfoCallBack(extInfo)
    -- 获取到邮件额外信息
    local uid = extInfo.uid
    extInfo = extInfo or self.m_extSnapshotInfos[uid]
    if self.m_mailExtraSnapshotCallback then
        self.m_mailExtraSnapshotCallback(extInfo)
    end
    gNotifierCenter:trigger(Events.MailExtraGetExtraSnapshotInfo, extInfo)
end

function MailExtraManager:doMailExtraAction(params, tableType)
    -- 数据库操作
    local type = params.type
    local contents = params.contents
    local uid = params.uid
    local dict = CCDictionary:create()
    if type then
        dict:setObject(CCString:create(tostring(type)), 'type')
    end
    if contents then
        -- contents = json.encode(contents)
        local dictContents = luaToDict(contents)
        dict:setObject(dictContents, 'contents')
    end
    if uid then
        dict:setObject(CCString:create(tostring(uid)), 'uid')
    end
    dict:setObject(CCString:create(tableType), 'table_type')
    MailController2:call("getInstance"):call("doMailExtraAction", dict)
end

function MailExtraManager:onMailExtraSql(dict)
    local tbl = dictToLuaTable(dict)
    local type = tbl.type
    local uid = tbl.uid
    if type == 0 then
        --查询
        if table.isNilOrEmpty(tbl.contents) then
            self:reqMailExtra(uid)
        else
            tbl.contents = tbl.contents
            self.m_extInfos[uid] = tbl
            self:dealGetExtraInfoCallBack(tbl)
        end
    end
end

function MailExtraManager:onMailExtraSnapshotSql(dict)
    local tbl = dictToLuaTable(dict)
    local type = tbl.type
    local uid = tbl.uid
    if type == 0 then
        --查询
        if table.isNilOrEmpty(tbl.contents) then
            self:reqMailExtraSnapshot(uid)
        else
            tbl.contents = tbl.contents
            self.m_extSnapshotInfos[uid] = tbl
            self:dealGetExtraSnapshotInfoCallBack(tbl)
        end
    end
end

function MailExtraManager:reqMailExtra(uid)
    -- 请求 newBattleReport
    local mailInfo = MailController:call("getMailInfoByMailUid", uid)
    if mailInfo == nil then
        mailInfo = self.m_dealMail
    end
    local userId = mailInfo:getProperty('ownerUid')
    if string.isNilOrEmpty(userId) then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        userId = playerInfo:getProperty('uid')
    end
    local params = {{"mailId",CCString:create(uid)}, {'tuid',CCString:create(userId)}}
    utils.requestServer('newBattleReport.data', params, nil, function ( tbl )
        local contents = tbl.contents
        params = {
            type = '1',
            uid = uid,
            contents = contents
        }
        if not table.isNilOrEmpty(contents) then
            self:doMailExtraAction(params, '0') --暂时不存储
        end

        local data = {
            contents = contents or {},
            uid = uid
        }
        self.m_extInfos[uid] = data
        self:dealGetExtraInfoCallBack(data)
	end )
end

function MailExtraManager:reqMailExtraSnapshot(uid)
    -- 请求 newBattleReport
    local mailInfo = MailController:call("getMailInfoByMailUid", uid)
    if mailInfo == nil then
        mailInfo = self.m_dealMail
    end
    local userId = mailInfo:getProperty('ownerUid')
    if string.isNilOrEmpty(userId) then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        userId = playerInfo:getProperty('uid')
    end
    local params = {{"mailId",CCString:create(uid)}, {'tuid',CCString:create(userId)}}
    utils.requestServer('newBattleReport.snapshot', params, nil, function ( tbl )
        local contents = tbl.contents
        params = {
            type = '1',
            uid = uid,
            contents = contents
        }
        if not table.isNilOrEmpty(contents) then
            self:doMailExtraAction(params, '1') --暂时不存储
        end

        local data = {
            contents = contents or {},
            uid = uid
        }
        self.m_extSnapshotInfos[uid] = data
        self:dealGetExtraSnapshotInfoCallBack(data)
	end )
end

function MailExtraManager:getExtraInfoByUid(uid)
    return self.m_extInfos[uid]
end

function MailExtraManager:getExtraSnapshotInfoByUid(uid)
    return self.m_extSnapshotInfos[uid]
end

function MailExtraManager:getExtraArmys(uid, isAtk, callback)
    -- 战报最佳、最差兵种展示
    self:getExtraInfo(uid, function ()
        local extInfo = self:getExtraInfoByUid(uid)
        local res = {{},{}}
        if table.isNilOrEmpty(extInfo) then
            if callback then
                callback(res)
            end
            return
        end
        local data = extInfo.contents
        res = {}
        local rank = data.def_rank
        if isAtk then
            rank = data.atk_rank
        end
        
        rank = rank or {} 

        table.insert(res,rank.kill_rank or {})
        table.insert(res,rank.loss_rank or {})
        for i,v in ipairs(res) do
            for _,info in ipairs(v) do
                info.open = nil
                --计算总数
                info.count = 0
                local childList = info.kill_list or info.loss_list or {}
                for __,child in ipairs(childList) do
                    if child.army_id ~= '-1' then
                        info.count = info.count+(tonumber(child.count) or 0)
                    end
                end
            end
        end
        if callback then
            callback(res)
        end
    end)
end

function MailExtraManager:getExtraKillFirst(uid, isAtk, callback)
    -- 最佳兵种
    self:getExtraInfo(uid, function ()
        local extInfo = self:getExtraInfoByUid(uid)
        local res = {}
        if table.isNilOrEmpty(extInfo) then
            if callback then
                callback(res)
            end
            return
        end
        local data = extInfo.contents
        res = {}
        local rank = {data.def_rank or {}, data.atk_rank or {}}
        if isAtk then
            rank = {data.atk_rank or {}, data.def_rank or {}}
        end
        for i,v in ipairs(rank) do
            local first = nil
            if not table.isNilOrEmpty(v.kill_rank) then
                first = v.kill_rank[1]
            end
            table.insert(res, first)
        end
        if callback then
            callback(res)
        end
    end)
end

function MailExtraManager:getExtraGraphic(uid, isAtk, callback)
    -- 图标数据
    self:getExtraInfo(uid, function ()
        local extInfo = self:getExtraInfoByUid(uid)
        local res = {}
        if table.isNilOrEmpty(extInfo) then
            if callback then
                callback(res)
            end
            return
        end
        local data = extInfo.contents
        res = data.def_ration
        if isAtk then
            res = data.atk_ration
        end
        -- 回合补齐
        if not table.isNilOrEmpty(res) then
            local killList = res.kill_ration or {}
            local survivalList = res.survival_ration or {}
            if #killList ~= #survivalList then
                local round = #killList
                local minList = survivalList
                if #survivalList>round then
                    round = #survivalList
                    minList = killList
                end
                for index = #minList+1, round do
                    minList[index] = minList[index-1]
                end
            end
        end
        if callback then
            callback(res)
        end
    end)
end

function MailExtraManager:getDealRound(uid, isAtk)
    -- 步骑弓车第几回合死完
    local res = {}
    local extInfo = self:getExtraInfoByUid(uid)
    if table.isNilOrEmpty(extInfo) then
        return res
    end
    local data = extInfo.contents
    local deal_round = data.def_deal_round
    if isAtk then
        deal_round = data.atk_deal_round
    end
    deal_round = deal_round or {}
    for k,v in pairs(deal_round) do
        -- type兵种类型 round第几回合
        local _data = {type = tonumber(k), round = tonumber(v)}
        table.insert(res, _data)
    end
    table.sort(res, function(a,b)
        return a.round<b.round
    end)
    return res
end

function MailExtraManager:getUserInfoByUid(mailUid, userUid)
    -- 获取玩家的信息
    local extInfo = self:getExtraInfoByUid(mailUid)
    if table.isNilOrEmpty(extInfo) then
        return nil
    end
    local user_ext_map = extInfo.contents.user_ext_map or {}
    return user_ext_map[userUid]

end

function MailExtraManager:getArmyBigType(armyType)
    -- 小兵种转大兵种
    armyType = tonumber(armyType)
    local tbl = {
        [ArmEnumType.ARM_BU]           = ArmyEnumBigType.ARM_BU,
        [ArmEnumType.ARM_QIANG]        = ArmyEnumBigType.ARM_BU,
        [ArmEnumType.ARM_RIDE]         = ArmyEnumBigType.ARM_QI,
        [ArmEnumType.ARM_RIDE_SHE]     = ArmyEnumBigType.ARM_QI,
        [ArmEnumType.ARM_GONG]         = ArmyEnumBigType.ARM_GONG,
        [ArmEnumType.ARM_NU]           = ArmyEnumBigType.ARM_GONG,
        [ArmEnumType.ARM_TOU_SHI_BING] = ArmyEnumBigType.ARM_CHE,
        [ArmEnumType.ARM_CHE]          = ArmyEnumBigType.ARM_CHE,
    }
    return tbl[armyType]
end

function MailExtraManager:isAttriTypeOK(str, pointType)
    --邮件类型
	if str == "" or str == "1" then
        return true
	end
	local battleType = MailController:call("ParseBattleMailType", pointType)
	for i,v in ipairs(string.split(str, ";") or {}) do
		if atoi(v) == battleType then
			return true
		end
	end
    return false
end

function MailExtraManager:isRellyShow(isRelly, rellyshow)
    --集结
	if isRelly and rellyshow == 2 then
		return false
	end
	return true
end

function MailExtraManager:getLordEffectInfo(mvpArray,mailInfo,isAtk)
    local res = {}
    local results = {}
    for i,v in ipairs(mvpArray) do
        local lordDetailIds = v
        res[i] = {}
        results[i] = {}
        for _, vv in ipairs(lordDetailIds) do
            res[i][tostring(vv)] = {id =vv, idx = i}
        end
    end

    local _effectArray
	if isAtk then
		_effectArray = {mailInfo:getProperty("atkWarEffect"), mailInfo:getProperty("dfWarEffect")}
	else
		_effectArray = {mailInfo:getProperty("dfWarEffect"), mailInfo:getProperty("atkWarEffect")}
	end
	local _dataEffect = {}
	for i,v in ipairs(_effectArray or {}) do
		for _,vv in ipairs(arrayToLuaTable(v) or {}) do
			for kkk,vvv in pairs(vv or {}) do
				local _value = tonumber(vvv) or 0
				if _value > 0.0001 or _value < -0.0001 then 
					_dataEffect[kkk] = _dataEffect[kkk] or {}
					if i == 1 then
						_dataEffect[kkk].left = _value
					else
						_dataEffect[kkk].right = _value
					end
				end
			end
		end
	end

    local effectMap = GeneralManager:call("getInstance"):getProperty("GeneralAttMap")
    local pointType = mailInfo:getProperty("pointType")
	local atkHelper = mailInfo:getProperty("atkHelper")
    local defHelper = mailInfo:getProperty("defHelper")
    local isRelly = (atkHelper and atkHelper:count() > 0) or (defHelper and defHelper:count() > 0)
    for k,v in pairs(effectMap or {}) do
        local lordId = tostring(k)
        for i = 1, #res do
            local resOne = res[i][lordId]
            if resOne and v:getProperty("bMail") and self:isAttriTypeOK(v:getProperty("situation"), pointType)
                and self:isRellyShow(isRelly, v:getProperty("rellyshow"))
                then
                
                local bAttack = v:getProperty("bAttack")
                local bDefence = v:getProperty("bDefence")
    
                local effectStr = v:getProperty("effect")
                local valueLeft = 0
                local valueRight = 0
                local effects = string.split(effectStr, "|") or {}
                for _,vv in ipairs(effects) do
                    local list = string.split(vv, ";")
                    local d = _dataEffect[list[1]]
                    if d then
                        if d.left then
                            if (isAtk and bAttack) or (not isAtk and bDefence) then
                                valueLeft = valueLeft + d.left
                            end
                        end
                        if d.right then
                            if (isAtk and bDefence) or (not isAtk and bAttack) then
                                valueRight = valueRight + d.right
                            end
                        end
                    end
                end
                if resOne.idx == 1 then
                    resOne.value = valueLeft
                else
                    resOne.value = valueRight
                end
                resOne.name = v:getProperty("name")
                resOne.order = v:getProperty("mail_order")
                resOne.type = v:getProperty("show")
                resOne.mark = v:getProperty("buff")
                table.insert(results[resOne.idx], resOne)
            end
        end
    end
    -- dump(res, '-----res')
    -- dump(results, '-----results')
    --排序
    for i, v in ipairs(results) do
        table.sort(v, function(a, b)
            return a.order < b.order
        end)
    end
    return results
end

function MailExtraManager:getLordDetailsByBigArmy(army)
    -- 根据兵种获取lordDetails
    army = tostring(army)
    local cfg = self:getMvpvalueCfgByArmy(army)
    local res = {}
    for i,v in ipairs(cfg) do
        table.insert(res, v.lordDetails)
    end
    return res
end

function MailExtraManager:getMVPValues(uid, isAtk, callback)
    -- 最佳属性
    self:getExtraInfo(uid, function ()
        local extInfo = self:getExtraInfoByUid(uid)
        local res = {}
        if table.isNilOrEmpty(extInfo) then
            if callback then
                callback(res)
            end
            return
        end
        local data = extInfo.contents
        local function getMaxArmy(armys)
            -- 最佳输出的兵种
            if table.isNilOrEmpty(armys) then
                return ''
            end
            local num = -1
            local army = ''
            for k,v in pairs(armys) do
                if tonumber(v)>num then
                    army = k
                    num = tonumber(v)
                end
            end
            return army
        end
        local kills = {data.def_kill_arm_t_r, data.atk_kill_arm_t_r}
        if isAtk then
            kills = {data.atk_kill_arm_t_r, data.def_kill_arm_t_r}
        end
        for k,v in ipairs(kills) do
            local atkArmy = getMaxArmy(v)
            local atkLordDetails = self:getLordDetailsByBigArmy(atkArmy)
            table.insert(res, atkLordDetails)
        end
        local mailInfo = MailController:call("getMailInfoByMailUid", uid)
        if mailInfo == nil then
            mailInfo = self.m_dealMail
        end
        local lordEffectInfo = self:getLordEffectInfo(res, mailInfo, isAtk)
        if callback then
            callback(lordEffectInfo)
        end
    end)
end

function MailExtraManager:getArmyIconByType(armyType)
    -- 获取兵种图片信息
    armyType = tonumber(armyType) or 1
    return ArmyIcons[armyType]
end

function MailExtraManager:getExtraSnapshotData(uid, isAtk, callback)
    -- 图标数据
    self:getExtraInfo(uid, function (data)
        if callback then
            callback(data)
        end
    end, "1")
end

return MailExtraManager