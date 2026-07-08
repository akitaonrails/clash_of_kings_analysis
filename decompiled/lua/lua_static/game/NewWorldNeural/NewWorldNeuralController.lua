-- 新联盟据点_UI 侧控制类：弹窗打开、监听 Net 通知；具体协议在 NewWorldNeuralNetController
--
-- 协议/沙盘常用字段（与服务器约定名一致，供 tile / 详情解析）：
--   st         当前状态段开始时间（秒级时间戳，与 et 同单位）
--   et         当前状态段结束时间
--   opConfigId 建筑模型/玩法配置 id，用于查静态表（外观、文案键等）
--   opState    建筑状态机取值，与下方 OpState 枚举对齐（若服务端数值不同，只改枚举或加映射函数）
--
local NewWorldNeuralController = class("NewWorldNeuralController")
local _NewWorldNeuralController_ = _NewWorldNeuralController_ or nil

--- 协议字段名（避免魔法字符串散落）
NewWorldNeuralController.FieldKey = {
    st = "st",
    et = "et",
    opConfigId = "opConfigId",
    opState = "opState",
}

--- NEUTRAL_OP 据点展示状态（对应需求图1～图5；数值须与后端 opState 一致，不一致时在此改）
NewWorldNeuralController.OpState = {
    CreateBuilding = 0, -- 创建建筑
    --- 图1：未开放首次争夺 — 无人占领 + 保护罩 + 首次争夺开启倒计时 + 奖励提示
    ClosedFirstContest = 1,
    --- 图2：开放争夺且无人占领（保护罩消失）；含首次可占、守军全撤、一战全灭等子情形，由扩展字段区分
    OpenUnclaimed = 2,
    --- 图3：已被占领，冲控制 — 联盟信息 + 完成控制所需时间 + 占领者头像
    OccupiedContesting = 3,
    --- 图4：已控制且在保护期内 — 控制联盟信息 + 保护罩 + 剩余保护时间
    ControlledShield = 4,
    --- 图5：保护结束 — 占领/控制联盟信息 + 无罩 + 剩余争夺时间
    OccupiedPostShield = 5,
}

--- opState -> 展示用多语言 id（供 getLang）；53169823 准备中 / 53169824 可争夺 / 53169825 保护
NewWorldNeuralController.OpStateDisplayLangIdMap = {
    [0] = "165175",
    [1] = "53169825",
    [2] = "53169824",
    [3] = "53169906",
    [4] = "53169825",
    [5] = "53169824",
}

--- 传入协议 opState，返回展示用多语言 id（供 getLang）；未配置状态回退 map[0]
function NewWorldNeuralController.getOpStateDisplayLangId(opState)
    local s = tonumber(opState)
    local map = NewWorldNeuralController.OpStateDisplayLangIdMap
    if s == nil then
        return map[0]
    end
    return map[s] or map[0]
end

function NewWorldNeuralController.getInstance()
    if not _NewWorldNeuralController_ then
        _NewWorldNeuralController_ = NewWorldNeuralController.new()
        guiCommonGlobal.controllerAutoPurge(_NewWorldNeuralController_)
    end
    return _NewWorldNeuralController_
end

function NewWorldNeuralController:ctor()
    
end

function NewWorldNeuralController:reqNewWorldNeuralBuildingList()
    local params = {
       
    }
    utils.requestServer('neutralOp.info', params, nil, function ( tbl )
        
        gNotifierCenter:trigger("neutralOp.info",tbl)
    end)
end

function NewWorldNeuralController:reqNewWorldNeuralArms(pointId)
     local params = {{"pointId", CCInteger:create(pointId)}}
        utils.requestServer("world.get.occupied.troops",params,nil,function ( tbl )
            gNotifierCenter:trigger("world.get.occupied.troops",tbl)
        end)
end

--- 队长遣返驻守队员（occupied.march.kick，与 TroopBuildingDetailView 一致）
function NewWorldNeuralController:reqRepatriateOccupiedMember(uuid, pointId)
    if not uuid or tostring(uuid) == "" then
        return
    end
    local params = {{"uuid", CCString:create(tostring(uuid))}}
    utils.requestServer("occupied.march.kick", params, nil, function()
        if pointId then
            self:reqNewWorldNeuralArms(pointId)
            CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE_SINGLE", CCInteger:create(pointId))
        end
    end)
end

--- 新联盟据点_打开列表面板（若已有 CCB：NewWorldNeuralList.ccbi）
function NewWorldNeuralController:openListView(param)
     LogController:sendUserBehaviorEvent("neutralOp", 2,"entry_alliance")
    local view = Drequire("game.NewWorldNeural.NewWorldNeuralBuilding"):create(param)
    if view then
        PopupViewController:addPopupView(view)
    end
end

--- 联盟主界面入口：新联盟据点相关 UI（由 C++ Cell_26 + fireEvent openNewWorldNeuralAlliancePanel 调用）
function NewWorldNeuralController:openAllianceEntry(param)
    param = param or {}
    param.fromAlliance = true
    local view = Drequire("game.NewWorldNeural.NewWorldNeuralDetails"):create(param)
    if view then
        PopupViewController:addPopupView(view)
    end
end


function NewWorldNeuralController:getBuildInfo(opConfigId) 
    return self:getNeutralOpBuildMap()[tostring(opConfigId)]
end

--- effectCenter.single 请求参数 `type`，与后端约定
NewWorldNeuralController.EFFECT_CENTER_TYPE_NEUTRAL_OP = "NEUTRAL_OP"

function NewWorldNeuralController.requestNeutralOpEffectCenterSingle()
    DataController.LuaEffectController:reqEffectInfoByKey(NewWorldNeuralController.EFFECT_CENTER_TYPE_NEUTRAL_OP)
end

--- 解析 `effectCenter.single` 写入 LuaEffectController 后的 NEUTRAL_OP 作用号（数值为 0 的不展示）
--- @return list<{ effectId, desc, valueStr, lineText }>
function NewWorldNeuralController.parseNeutralOpEffectCenterRows()
    local luaEff = DataController.LuaEffectController
    local typeKey = NewWorldNeuralController.EFFECT_CENTER_TYPE_NEUTRAL_OP
    local map = luaEff:getEffectInfoByKey(typeKey)
    local keys = {}
    for k, _ in pairs(map or {}) do
        keys[#keys + 1] = k
    end
    table.sort(keys, function(a, b)
        local na, nb = tonumber(a), tonumber(b)
        if na and nb then
            return na < nb
        end
        return tostring(a) < tostring(b)
    end)
    local rows = {}
    for _, effectKey in ipairs(keys) do
        local val = map[effectKey]
        local numVal = tonumber(val)
        if numVal ~= nil and numVal ~= 0 then
            local effStr = tostring(effectKey)
            local descKey = luaEff:getEffectDescStr(effStr)
            local desc = (descKey and descKey ~= "") and getLang(descKey) or effStr
            local valueStr = luaEff:getEffectFormatStr(effStr, val)
            rows[#rows + 1] = {
                effectId = effStr,
                desc = desc,
                valueStr = valueStr,
                lineText = desc .. "  " .. valueStr,
                effectPairStr = effStr .. ":" .. tostring(val),
            }
        end
    end
    return rows
end

--- `luaxml_neutralOp.effect`：`作用号id;数值`，与 `effect_format` 表配套（逻辑与 NeuralBuildingPanle 一致）
function NewWorldNeuralController.formatNeutralOpEffectDisplay(effectCsv)
    if not effectCsv or effectCsv == "" then
        return nil, nil
    end
    local effect = string.split(effectCsv, ";")
    if not effect[1] or not effect[2] then
        return nil, nil
    end
    local des = CCCommonUtilsForLua:getPropByIdGroup("effect_format", effect[1], "desc")
    local format = CCCommonUtilsForLua:getPropByIdGroup("effect_format", effect[1], "format")
    local fmt = tonumber(format) or 0
    local vRaw = string.match(tostring(effect[2] or ""), "^%s*(.-)%s*$") or ""
    local numVal = tonumber(vRaw)
    local valueStr
    if numVal ~= nil then
        if numVal > 0 then
            valueStr = "+" .. tostring(numVal)
        elseif numVal < 0 then
            valueStr = tostring(numVal)
        else
            valueStr = "0"
        end
    else
        valueStr = vRaw
    end
    if fmt == 0 then
        valueStr = valueStr .. "%"
    end
    local descStr = des and getLang(des) or ""
    if descStr == "" then
        descStr = tostring(effect[1])
    end
    return descStr, valueStr
end

--- 小地图等：按协议 configId 取静态表 icon 字段名（与 C++ getLuaXmlPropByIdGroup("luaxml_neutralOp", ...) 同源）；表暂无 icon 时用 position_civFort 与其它建筑区分
function NewWorldNeuralController.getMinimapIconName(configId)
    local cfg = NewWorldNeuralController.getInstance():getBuildInfo(configId)
    if cfg and cfg.icon and cfg.icon ~= "" then
        return cfg.icon
    end
    return "position_civFort"
end
function NewWorldNeuralController:getNeutralOpBuildMap() 
    if  self.neutralOpBuildMap then 
        return  self.neutralOpBuildMap  
     end 

     local subCfg  = luaXmlController:getGroupByKey("luaxml_neutralOp") or {}

     self.neutralOpBuildMap  = {}

     for _, v in pairs(subCfg) do 
        self.neutralOpBuildMap[v.id] = v 
     end 

     return self.neutralOpBuildMap
end

--- 邮件 / 战报：展示用据点名（仅 opConfigId，NEUTRAL_OP 无 option_build_id）
function NewWorldNeuralController:mailTargetDisplayNameFromData(data)
    local opId = data.opConfigId
    if opId == nil or tostring(opId) == "" then
        return getLang("53169801")
    end
    local cfg = self:getBuildInfo(tostring(opId))
    if cfg and cfg.name and cfg.name ~= "" then
        return getLang(cfg.name)
    end
    return getLang("53169801")
end

function NewWorldNeuralController:onNeutralOpPopMaiInfo(dict)
    local data = dictToLuaTable(dict)
    local nameText = ""
    if data.battleType == 3 then
        if data.reportState == 0 then
            local cityName = self:mailTargetDisplayNameFromData(data)
            nameText = (data.isAtt == 1 or data.isatkHelp == 1) and getLang("52661256", cityName) or getLang("52661258", cityName)
        else
            local cityName = self:mailTargetDisplayNameFromData(data)
            nameText = (data.isAtt == 1 or data.isatkHelp == 1) and getLang("52661257", cityName) or getLang("52661259", cityName)
        end
    elseif data.battleType == 36 then
        local name = getLang("52661123")
        if data.reportState == 0 then
            nameText = (data.isAtt == 1 or data.isatkHelp == 1) and getLang("52661256", name) or getLang("52661258", name)
        else
            nameText = (data.isAtt == 1 or data.isatkHelp == 1) and getLang("52661257", name) or getLang("52661259", name)
        end
    elseif data.battleType == 37 then
        local name = getLang("52661109")
        if data.reportState == 0 then
            nameText = (data.isAtt == 1 or data.isatkHelp == 1) and getLang("52661256", name) or getLang("52661258", name)
        else
            nameText = (data.isAtt == 1 or data.isatkHelp == 1) and getLang("52661257", name) or getLang("52661259", name)
        end
    end
    dict:setObject(CCString:create(nameText), "nameText")
end

function NewWorldNeuralController:onNeutralOpMaiTips(dict)
    local data = dictToLuaTable(dict)
    local nameText, contentText = "", ""
    if data.battleType == 3 or data.battleType == 4 then
        if data.reportState == 0 then
            local cityName = self:mailTargetDisplayNameFromData(data)
            nameText = (data.isAtt == 1) and getLang("52661256", cityName) or getLang("52661258", cityName)
        else
            local cityName = self:mailTargetDisplayNameFromData(data)
            nameText = (data.isAtt == 1) and getLang("52661257", cityName) or getLang("52661259", cityName)
        end
        if (data.isBigLoss == 1) then
            contentText = getLang("105535")
        end
    elseif data.battleType == 36 then
        local name = getLang("52661123")
        if data.reportState == 0 then
            nameText = (data.isAtt == 1) and getLang("52661256", name) or getLang("52661258", name)
        else
            nameText = (data.isAtt == 1) and getLang("52661257", name) or getLang("52661259", name)
        end
        local battleName = (data.isAtt == 1) and data.defName or data.attName
        contentText = getLang("52661260", battleName, name)
    elseif data.battleType == 37 then
        local name = getLang("52661109")
        if data.reportState == 0 then
            nameText = (data.isAtt == 1) and getLang("52661256", name) or getLang("52661258", name)
        else
            nameText = (data.isAtt == 1) and getLang("52661257", name) or getLang("52661259", name)
        end
        local battleName = (data.isAtt == 1) and data.defName or data.attName
        contentText = getLang("52661260", battleName, name)
    end
    dict:setObject(CCString:create(nameText), "nameText")
    dict:setObject(CCString:create(contentText), "contentText")
end

function NewWorldNeuralController:onNeutralOpMaiInfo(dict)
    local data = dictToLuaTable(dict)
    local nameText, contentText = "", ""
    if data.battleType == 3 then
        if data.reportState == 0 then
            local cityName = self:mailTargetDisplayNameFromData(data)
            nameText = (data.isAtt == 1) and getLang("52661256", cityName) or getLang("52661258", cityName)
        else
            local cityName = self:mailTargetDisplayNameFromData(data)
            nameText = (data.isAtt == 1) and getLang("52661257", cityName) or getLang("52661259", cityName)
        end
        if (data.isBigLoss == 1) then
            contentText = getLang("105535")
        end
    elseif data.battleType == 36 then
        local name = getLang("52661123")
        if data.reportState == 0 then
            nameText = (data.isAtt == 1) and getLang("52661256", name) or getLang("52661258", name)
        else
            nameText = (data.isAtt == 1) and getLang("52661257", name) or getLang("52661259", name)
        end
        local battleName = (data.isAtt == 1) and data.defName or data.attName
        contentText = getLang("52661260", battleName, name)
    elseif data.battleType == 37 then
        local name = getLang("52661109")
        if data.reportState == 0 then
            nameText = (data.isAtt == 1) and getLang("52661256", name) or getLang("52661258", name)
        else
            nameText = (data.isAtt == 1) and getLang("52661257", name) or getLang("52661259", name)
        end
        local battleName = (data.isAtt == 1) and data.defName or data.attName
        contentText = getLang("52661260", battleName, name)
    end
    dict:setObject(CCString:create(nameText), "nameText")
    dict:setObject(CCString:create(contentText), "contentText")
end

function NewWorldNeuralController:onNeutralOpMailEncamp(dict)
    local data = dictToLuaTable(dict)
    local name = self:mailTargetDisplayNameFromData(data)
    local nameText = getLang("108766", name)
    local pos = WorldController:call("getPointByIndex", data.pointId)
    local contentText = getLang("105538", name, pos.x, pos.y)
    dict:setObject(CCString:create(nameText), "nameText")
    dict:setObject(CCString:create(contentText), "contentText")
end

--- C++ getNeutralOpBuildName / 援军浮层：写入 name、pic、scale、x、y
function NewWorldNeuralController:fillBuildNameDisplayDict(dict)
    local tbl = dictToLuaTable(dict)
    if not tbl then
        return
    end
    CCLoadSprite:call("loadDynamicResourceByName", "NeutralOp_face")
    local opId = tbl.opConfigId
    if opId == nil then
        opId = ""
    end
    opId = tostring(opId)
    local cfg = self:getBuildInfo(opId)
    local name = getLang("53169801")
    local pic = "position_civFort"
    if cfg then
        if cfg.name and cfg.name ~= "" then
            name = getLang(cfg.name)
        end
        if cfg.pic and cfg.pic ~= "" then
            pic = cfg.pic
        end
    end
    dict:setObject(CCString:create(name), "name")
    dict:setObject(CCString:create(pic .. ".png"), "pic")
    dict:setObject(CCString:create("0.2"), "scale")
    dict:setObject(CCString:create("0"), "x")
    dict:setObject(CCString:create("0"), "y")
end

--- 登录同步：服务端可在 dict 中下发 neutralOp.msgSwitch（0|1），或兼容旧字段 neutralOpMsgShow。
--- 未下发时不修改本地 UserDefault，避免覆盖仅客户端存在的旧状态。
function NewWorldNeuralController:syncMsgShowFromLoginDict(dict)
    if dict == nil or dict.objectForKey == nil then
        return
    end
    local neutralOp = dict:objectForKey("neutralOp")
    if neutralOp ~= nil and neutralOp.objectForKey ~= nil and neutralOp:objectForKey("msgSwitch") ~= nil then
        local s = neutralOp:valueForKey("msgSwitch"):getCString()
        local v = tonumber(s)
        if v == 0 or v == 1 then
            cc.UserDefault:getInstance():setBoolForKey("ISetting_StrongholdMsg", v == 1)
            cc.UserDefault:getInstance():flush()
        end
        return
    end
    if dict:objectForKey("neutralOpMsgShow") == nil then
        return
    end
    local s = dict:valueForKey("neutralOpMsgShow"):getCString()
    local v = tonumber(s)
    if v ~= 0 and v ~= 1 then
        return
    end
    cc.UserDefault:getInstance():setBoolForKey("ISetting_StrongholdMsg", v == 1)
    cc.UserDefault:getInstance():flush()
end

return NewWorldNeuralController
