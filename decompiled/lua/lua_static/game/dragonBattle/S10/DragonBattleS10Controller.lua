-- 巨龙S10控制类，包括协议和数据处理
local DragonBattleS10Controller = class("DragonBattleS10Controller")
local _DragonBattleS10Controller_ = _DragonBattleS10Controller_ or nil

local EmployeeErrorMsg = {
    [0] = "114004",
    [2] = "52145738",
    [3] = "682036",
    [4] = "113910",
    [5] = "52376362",
    [6] = "10200504",
    [7] = "80000354",
}

local ChooseCellType = {
    ChooseTeam = 1,
    ChooseTroop = 2,
    ShowTeam = 3,
    ShowTroop = 4,
    AddMark = 5,
    ShowMark = 6,
}

local WarmUpActId = "57696"

local MarkPicArr = {
    "DBS10_team_1.png",  
    "DBS10_team_2.png",
    "DBS10_team_3.png",  
    "DBS10_team_4.png",
    "lmbj_icon_01.png",
    "lmbj_icon_02.png",
    "lmbj_icon_03.png",
    "lmbj_icon_04.png",
    "lmbj_icon_05.png",
}

local employeeEndCmdStr = "dragon_s10_employee.enterFight"
local DragonBattleS10EmployeeEnterCommand = class("DragonBattleS10EmployeeEnterCommand", LuaCommandBase)
function DragonBattleS10EmployeeEnterCommand:create(allianceId)
    local ret = DragonBattleS10EmployeeEnterCommand.new()
    ret:initWithName(employeeEndCmdStr)
    ret:putParam("allianceId", CCString:create(allianceId))
    return ret
end

function DragonBattleS10EmployeeEnterCommand:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= employeeEndCmdStr then
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)  
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    
    SceneController:call("setChangeSceneType", BattleChangeType.Dragon)
    GameController:call("crossServerHandler", params, true)
    return true
end

function DragonBattleS10Controller.getInstance()
    if not _DragonBattleS10Controller_ then
        _DragonBattleS10Controller_ = DragonBattleS10Controller.new()
    end
    return _DragonBattleS10Controller_
end

function DragonBattleS10Controller:ctor()
    self.employeeData = {}
    self.employeeNum = 0
    self.unlockEmployItems = {}
    self.buildMarkData = {}
    self.ChooseCellType = ChooseCellType
    self.MarkPicArr = MarkPicArr
    self.commandPermissions = 0
    self.battleType = 1 --巨龙常规赛，2季后赛 
    self.isInSetTeamAni = false
    self.isFightNumToMax = false
    self.isGetWarmUpReward = false
    self:getEmployUnlockConfig()
    self:getCommandTeamNum()
end

function DragonBattleS10Controller:purge()
    self.employeeData = nil
    self.employeeNum = 0
    self.unlockEmployItems = nil
    self.buildMarkData = nil
    self.commandPermissions = nil
    self.isInSetTeamAni = nil
    self.isFightNumToMax = nil
end

function DragonBattleS10Controller:initData()
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if (serverType == ServerType.SERVER_DRAGON_BATTLE 
        or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL
        or serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR)
    and  (CCCommonUtilsForLua:isFunOpenByKey("dc_S10_command")
            or (GlobalData:call("shared"):getProperty("obing") 
                and CCCommonUtilsForLua:isFunOpenByKey("dc_S10_command_ob")))  then
        self:reqGetCommandMarks()
    end
end

-- 出战界面雇佣位置协议
function DragonBattleS10Controller:reqEmployeeData()
    utils.requestServer('dragon_s10_employee.data', nil, nil, function ( tbl )
        -- dump( tbl, 'dragon_s10_employee.data,,,' , 10)
        self.employeeData = tbl.posArray or {}
        self.battleType = atoi(tbl.battleType)
        self.employeeNum = atoi(tbl.employeeNum)
        gNotifierCenter:trigger("MsgDragonBattleS10EmployeeData", tbl)
    end )
end

-- 解锁雇佣位
function DragonBattleS10Controller:reqUnlockEmployee(pos)
    local  rp= {
		{"pos",CCInteger:create(atoi(pos))},
	}
    utils.requestServer('dragon_s10_employee.uplock', rp, nil, function ( tbl )
        -- dump( tbl, 'dragon_s10_employee.uplock,,,' , 10)
        if tbl.activeUid then
            local strTbl = string.split(tbl.activeUid, "|")
            if strTbl and strTbl[1] == utils.getSelfUid() then
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000344"))
            else
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000358"))
            end
        end
        gNotifierCenter:trigger("MsgDragonBattleS10UpdataEmployee", tbl)
    end )
end

-- 输入王国号和用户名邀请,信息有效返回战力
function DragonBattleS10Controller:reqEmployeeCheck(targetServerId, seachrName)
    local  rp= {
		{"targetServerId",CCInteger:create(atoi(targetServerId))},
        {"seachrName",CCString:create(seachrName)},
	}
    utils.requestServer('dragon_s10_employee.check', rp, nil, function ( tbl )
        -- dump( tbl, 'dragon_s10_employee.check,,,' , 10)
        if atoi(tbl.code) == 1 then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("132016"), 3, 0, true)
            gNotifierCenter:trigger("MsgDragonBattleS10CheckEmployee", tbl)
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang(EmployeeErrorMsg[atoi(tbl.code)]))
        end
    end )
end

-- 发送邀请/取消邀请
function DragonBattleS10Controller:reqEmployeeInvite(targetUid, pos, cancel)
    local  rp= {
		{"pos",CCInteger:create(atoi(pos))},
        {"targetUid",CCString:create(targetUid)},
	}
    if cancel then
        table.insert(rp, {"cancel",CCInteger:create(atoi(cancel))})
    end
    
    utils.requestServer('dragon_s10_employee.invite', rp, nil, function ( tbl )
        -- dump( tbl, 'dragon_s10_employee.invite,,,' , 10)
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000344"))
        gNotifierCenter:trigger("MsgDragonBattleS10UpdataEmployee", tbl)
    end )
end

-- 接受邀请/拒绝邀请
function DragonBattleS10Controller:reqEmployeeReply(targetAllianceId, targetServerId, cancel)
    local  rp= {
		{"targetServerId",CCInteger:create(atoi(targetServerId))},
        {"targetAllianceId",CCString:create(targetAllianceId or "")},
	}
    if cancel then
        table.insert(rp, {"cancel",CCInteger:create(atoi(cancel))})
    end
    
    utils.requestServer('dragon_s10_employee.reply', rp, nil, function ( tbl )
        -- dump( tbl, 'dragon_s10_employee.reply,,,' , 10)
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000344"))
        if atoi(tbl.code) == 1 then
            gNotifierCenter:trigger("MsgDragonBattleS10UpdataEmployee", tbl)
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang(EmployeeErrorMsg[atoi(tbl.code)]))
        end
    end )
end

-- 设置出战/取消出战
function DragonBattleS10Controller:reqEmployeeSetOut(pos, cancel)
    local  rp= {
		{"pos",CCInteger:create(atoi(pos))},
	}
    if cancel then
        table.insert(rp, {"cancel",CCInteger:create(atoi(cancel))})
    end
    utils.requestServer('dragon_s10_employee.setOut', rp, nil, function ( tbl )
        -- dump( tbl, 'dragon_s10_employee.setOut,,,' , 10)
        gNotifierCenter:trigger("MsgDragonBattleS10UpdataEmployee", tbl)
    end )
end

-- 出战管理界面协议
function DragonBattleS10Controller:reqTeamMember(playoff)
    self.playoff = playoff
    local  rp= {
		{"playoff",CCBool:create(playoff)},
	}
    utils.requestServer('dragon.battle.alliance.info', rp, nil, function ( tbl )
        -- dump( tbl, 'dragon.battle.alliance.info,,,' , 10)
        self.commandPermissions = atoi(tbl.commandPermissions)
        self.isInSetTeamAni = false
        gNotifierCenter:trigger("MsgDragonBattleS10GetTeamMember", tbl)
    end, false , function ()
        self.isInSetTeamAni = false
    end )
end

-- 设置所属小队[原服]
function DragonBattleS10Controller:reqSetTeam(targetUid, commandTeamId, pos, curTeamId)
    local  rp= {
		{"targetUid",CCString:create(targetUid)},
        {"commandTeamId",CCInteger:create(atoi(commandTeamId))},
        {"curTeamId",CCInteger:create(atoi(curTeamId))},
	}
    utils.requestServer('dragon_s10_command.setTeam', rp, nil, function ( tbl )
        -- dump( tbl, 'dragon_s10_command.setTeam,,,' , 10)
        gNotifierCenter:trigger("MsgDragonBattleS10SetTeam", tbl)
        local aniParam = {
            originPos = pos,
            toIndex = commandTeamId
        }
        gNotifierCenter:trigger("MsgDragonBattleChooseTeamFinish", aniParam)
    end,false, function ()
        self:reqTeamMember(self.playoff)
    end )
end

-- 设置主战兵种[原服]
function DragonBattleS10Controller:reqSetTroop(commandTroopType)
    local  rp= {
		{"commandTroopType",CCInteger:create(commandTroopType)},
	}
    utils.requestServer('dragon_s10_command.setTroop', rp, nil, function ( tbl )
        -- dump( tbl, 'dragon_s10_command.setTroop,,,' , 10)
        gNotifierCenter:trigger("MsgDragonBattleS10SetTroop", tbl)
        self:reqTeamMember(self.playoff)
    end )
end

-- 约束R4的编辑权限[原服]
function DragonBattleS10Controller:reqRestrictedR4()
    utils.requestServer('dragon_s10_command.restrictedR4', nil, nil, function ( tbl )
        -- dump( tbl, 'dragon_s10_command.restrictedR4,,,' , 10)
        self.commandPermissions = atoi(tbl.commandPermissions)
        gNotifierCenter:trigger("MsgDragonBattleS10RestrictedR4", tbl)
    end )
end

-- 标记【战场服】
function DragonBattleS10Controller:reqCommandMark(pointId, note, mark, cutdown, carriageUuid)
    local  rp= {
        {"pointId",CCInteger:create(atoi(pointId))},
        {"mark",CCInteger:create(atoi(mark))},
	}
    if note then 
        table.insert(rp, {"note",CCString:create(note)})
    end
    if cutdown then 
        table.insert(rp, {"cutdown",CCInteger:create(atoi(cutdown))})
    end
    if carriageUuid then
        table.insert(rp, {"carriageUuid",CCString:create(carriageUuid)})
    end
    utils.requestServer('dragon_s10_command.mark', rp, nil, function ( tbl )
        -- dump( tbl, 'dragon_s10_command.mark,,,' , 10)
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000344"))
    end )
end

-- 进场后获取本场的所有标记【战场服】
function DragonBattleS10Controller:reqGetCommandMarks()
    utils.requestServer('dragon_s10_command.getMarks', nil, nil, function ( tbl )
        dump( tbl, 'dragon_s10_command.getMarks,,,' , 10)
        -- gNotifierCenter:trigger("MsgDragonBattleS10GetMarks", tbl)
        self:setCommandMark(tbl.markArr)
    end )
end

-- 获取巨龙内数据对比排行详情[战场服]
function DragonBattleS10Controller:reqComparisondetail(rankType)
    local rp= {
		{"rankType",CCString:create(rankType)},
	}
    utils.requestServer('dragon_s10_command.comparisondetail', rp, nil, function ( tbl )
        dump( tbl, 'dragon_s10_command.comparisondetail,,,' , 10)
        gNotifierCenter:trigger("MsgDragonBattleS10Comparisondetail", tbl)
    end )
end

-- 巨龙预热活动领奖
function DragonBattleS10Controller:getWarmUpDailyReward()
    utils.requestServer('dragonbattle_sign.sign', nil, nil, function ( tbl )
        -- dump( tbl, 'dragonbattle_sign.sign,,,' , 10)
        if tbl.rewarditem then
            GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(tbl.rewarditem), true)
        end
        self.isGetWarmUpReward = true
        gNotifierCenter:trigger("MsgDragonBattleS10GetWarmUpReward", tbl)
    end )
end

function DragonBattleS10Controller:sendCmdChoose(type, index, data)
    if type == self.ChooseCellType.ChooseTeam then
        self:reqSetTeam(data.uid, index, data.pos, data.curTeamId)
    elseif type == self.ChooseCellType.ChooseTroop then
        self:reqSetTroop(index)
    elseif type == self.ChooseCellType.AddMark then 
        self:reqCommandMark(data.pointId, data.note, index, data.cutdown)
    end
end

function DragonBattleS10Controller:getChooseName(type, index)
    local des = {
        [1] = {"52525377", "52525378", "52525379", "52525380"},
        [2] = {"683054", "683055", "683056", "683057", "9711877"},
    }
    if type == self.ChooseCellType.ChooseTeam 
    or type == self.ChooseCellType.ShowTeam then
        return getLang(des[1][index] or "")
    elseif type == self.ChooseCellType.ChooseTroop 
    or type == self.ChooseCellType.ShowTroop then
        return getLang(des[2][index] or "")
    end
end


function DragonBattleS10Controller:setCommandMark(markArr)
    self.buildMarkData = {}
    for k, v in ipairs(markArr or {}) do
        if v.allianceId == PlayerInfoController:getAllianceId() then
            self.buildMarkData[v.pointId] = v
        end
    end
    gNotifierCenter:trigger("MsgDragonBattleS10UpdateAllMapMark")
end

function DragonBattleS10Controller:updateOneCommandMark(data)
    dump(data, "updateOneCommandMark", 10)
    if not table.isNilOrEmpty(data) 
    and data.allianceId == PlayerInfoController:getAllianceId() then
        self.buildMarkData[data.pointId] = data
        gNotifierCenter:trigger("MsgDragonBattleS10UpdateSingleMapMark", data)
    end
end

function DragonBattleS10Controller:employeeEnterBattle(allianceId)
    if DynamicResourceController2:call("checkDynamicResource", "dragon_map") and DynamicResourceController2:call("checkDynamicResource", "dragonGlobal") then 
        local function enterBattle(  )
            local cmd = DragonBattleS10EmployeeEnterCommand:create(allianceId)
            cmd:send()
            GameController:call("showWaitInterface")
        end

        -- YesNoDialog:call("show", _lang_2("140366", info:call("getName"), tostring(info:call("getCNT"))), cc.CallFunc:create(enterBattle))
    
        enterBattle()
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("140218"), 3, 0, true)
    end
end

function DragonBattleS10Controller:employAuthority()
    local rank = self:getSelfAllianceRank()
    local authority = rank >= 4
    return authority
end

function DragonBattleS10Controller:setAllianceFlag(icon, node, width)
    if icon == "" or icon == nil then
        icon = "Allance_flay"
    end

    icon = icon .. ".png"
    node:removeAllChildren()
    local flag = AllianceFlagPar:call("create", icon)
    flag = tolua.cast(flag, "cc.Node")
    flag:setScale(width/flag:getContentSize().width)
    node:addChild(flag) 
end

function DragonBattleS10Controller:getSelfAllianceRank()
	local rank = 0
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if playerInfo:call("isInAlliance") then
		local allianceInfo = playerInfo:getProperty("allianceInfo")
		rank = allianceInfo:getProperty("rank")
	end
	return rank
end

function DragonBattleS10Controller:getEmployUnlockConfig()
    local k1 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S10", "k1") or ""
    -- k1 = "250012;100|36009413;10|36009413;10" -- 测试
    self.unlockEmployItems = string.splitNSep( k1, "|;" )
end

function DragonBattleS10Controller:getCommandTeamNum()
    local k2 = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S10", "k2")) or 4
    -- k2 = 4 -- 测试
    self.commandTeamNum = k2
end

function DragonBattleS10Controller:getCommandTeamBgById(id)
    local picIcon = string.format("DBS10_team_%d.png", id)
    local sf = utils.getSafeSpriteFrame(picIcon, "blankFrame.png")
    return sf
end

function DragonBattleS10Controller:getCommandRoleBgById(id)
    local picIcon = string.format("DBS10_troop_%d.png", id)
    local sf = utils.getSafeSpriteFrame(picIcon, "blankFrame.png")
    return sf
end

function DragonBattleS10Controller:getCommandMarkBgById(id)
    -- 1:小队1, 2:小队2,3:小队3,4:小队4,5:攻击(全员可见),6:防守(全员可见),7:太阳(全员可见),8:月亮(全员可见),9:星星(全员可见) |
    local picIcon = MarkPicArr[id] or "lmbj_icon_01.png"
    local sf = utils.getSafeSpriteFrame(picIcon, "blankFrame.png")
    return sf
end

function DragonBattleS10Controller:initEditBox(editNode, inputType, placeHolder, showBg, fontSize, backParam, limitNum, fontColor, pholderFColor)
    editNode:removeAllChildren()
	--输入框
	local editSize = editNode:getContentSize()
    local textBg = showBg and "frame_3.png" or "blankFrame.png"
	local sprite9 = CCLoadSprite:call("createScale9Sprite", textBg)
    local editBox = CCEditBox:create(editSize, sprite9)
    local inputLen = 20
    if inputType == 1 then -- 数字
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    elseif inputType == 2 then -- 邮箱
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_EMAILADDR)
    else
        inputLen = 30
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY)
    end
    local txtFontColor = fontColor and fontColor or cc.c3b(193,226,231)
	-- editBox:setText(getLang(""))
	editBox:setMaxLength(inputLen)
	editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
	editBox:setFontColor(txtFontColor)
	editBox:setFontSize(fontSize)
    editBox:setPlaceHolder(placeHolder)
    if pholderFColor then
        -- editBox:setPlaceholderFontColor(pholderFColor) 
        editBox:setPlaceholderFontSize(fontSize) --出战
    end
	editBox:setPosition(ccp(editSize.width/2, editSize.height/2))
	editNode:addChild(editBox)

	local function editCB(strEventName,pSender)
		if tostring(pSender) == "began" then
			-- self.m_editOpen = true
		elseif tostring(pSender) == "ended" then
			
		elseif tostring(pSender) == "return" then
            
        elseif tostring(pSender) == "changed" then
            
            -- 输入内容改变时调用
            editBox:setFontColor(txtFontColor)
            editBox:setText(editBox:getText())
            if backParam then
                gNotifierCenter:trigger("MsgDragonBattleS10EidtBoxBackParam", backParam)
            end
            if limitNum and atoi(editBox:getText()) > limitNum then
                editBox:setText(limitNum)
            end
		end
	end
    editBox:registerScriptEditBoxHandler(editCB) 
    return editBox
end

function DragonBattleS10Controller:getBuildNameByType(id)
    local buildName = ""
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    local xmlData = nil
    if serverType == ServerType.SERVER_DRAGON_BATTLE then
        xmlData = CCCommonUtilsForLua:getGroupByKey("wa_build")
    elseif serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then
        xmlData = luaXmlController:getGroupByKey("luaxml_dbterritorial_war_building")
    else
        xmlData = CCCommonUtilsForLua:getGroupByKey("wag_build")
    end
    for k,v in pairs(xmlData or {}) do
        if atoi(v.id) == atoi(id) then
            buildName = v.name
            break
        end
    end
    return getLang(buildName)
end

function DragonBattleS10Controller:getBuildNameByPointPos(pos)
    
    local buildName = ""
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    local xmlData = nil
    if serverType == ServerType.SERVER_DRAGON_BATTLE then
        xmlData = CCCommonUtilsForLua:getGroupByKey("wa_build_c")
    else
        xmlData = CCCommonUtilsForLua:getGroupByKey("wag_build_c")
    end
    if xmlData then
        for k,v in pairs(xmlData) do
            local locationTbl = string.split(v.location, ";")
            if locationTbl[1] == tostring(pos.x) 
            and locationTbl[2] == tostring(pos.y) then
                buildName = self:getBuildNameByType(atoi(v.item_id))
            end
        end
    end 
    return buildName
end

function DragonBattleS10Controller:isCommandMarkShowByMarkId(id)
    local show = false
    if id <1 or id > 9 then
        return show
    end
    local commandTeamId = AllianceManager:call("getInstance"):call("getCommandTeamId")
    -- AllianceManager:call("getInstance"):call("getCommandTroopType")
    local commandPermissions = AllianceManager:call("getInstance"):call("getCommandPermissions")
    local rank = self:getSelfAllianceRank()
    if rank == 5 or (rank == 4 and commandPermissions ~= 1) then
        show = true
    else
        show = id == commandTeamId or id > 4
    end
    return show
end


function DragonBattleS10Controller:createWarmUpUIIcon() 
    if ActivityController.getInstance():isActivityOpenWithTime(WarmUpActId) 
    and isCrossServerNow() == false then
        self:tryCreateIcon()
    end
end

function DragonBattleS10Controller:getWarmUpActId()
    return WarmUpActId
end

function DragonBattleS10Controller:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function DragonBattleS10Controller:getIconConfig()
	return {iconName = "game.dragonBattle.S10.warmUp.DragonBattleS10WarmUpEnterIcon", iconType = 1, order = 1.62}
end

function DragonBattleS10Controller:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

return DragonBattleS10Controller
