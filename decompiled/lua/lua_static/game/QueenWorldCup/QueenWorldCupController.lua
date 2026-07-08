local QueenWorldCupController = class("QueenWorldCupController")
local _QueenWorldCupController_ = _QueenWorldCupController_ or nil

QUEENWORLDCUPCMD = {
    INFO = "info",
    SEARCH = "search",
    PAGE = "page",
    CREATE = "create",
    APPLY = "apply",
    DISAPPLY = "disapply",
    AGREE = "agree",
    DISAGREE = "disagree",
    QUIT = "quit",
    TRANSFER = "transfer",
    REMOVE = "remove",
    RENAME = "rename",
    TEAMINFO = "teaminfo",
    MYAPPLY = "myapply",
}

QUEENWORLDCUPTEAMSTATUS = {
    NOTEAM = 1, -- 自己未加入队伍
    NOTLEADER = 2, -- 有队伍不是队长
    LEADER = 3, -- 有队伍是队长
}

QUEENWORLDCUPTEAMCELLTYPE = {
    INFO = 1, -- 队伍信息列表
    APPLY = 2, -- 申请列表
}

QUEENWORLDCUPTEAMMEMBEROP = {
    CHECK = 1, -- 查看队员
    REMOVE = 2, -- 移除队员
    TRANSFER = 3, -- 转移队长
    AGREE = 4, -- 同意申请
}

-------------------------------------------- 1.主界面信息 --------------------------------------------
local QUEENWORLDCUP_INFO_COMMAND = "crossteam.info"
local QueenWorldCupInfoCommand = class("QueenWorldCupInfoCommand", LuaCommandBase)

function QueenWorldCupInfoCommand:create()
    local ret = QueenWorldCupInfoCommand.new()
    ret:initWithName(QUEENWORLDCUP_INFO_COMMAND)
    return ret
end

function QueenWorldCupInfoCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    Dprint("QueenWorldCupInfoCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("QueenWorldCupRemoveWait")
        return tbl
    end

    QueenWorldCupController.getInstance():parseDataBack(QUEENWORLDCUPCMD.INFO, tbl)
    return true
end
----------------------------------------------------------------------------------------

-------------------------------------------- 2.搜索队伍 --------------------------------------------
local QUEENWORLDCUP_SEARCH_COMMAND = "crossteam.search"
local QueenWorldCupSearchCommand = class("QUEENWORLDCUP_SEARCH_COMMAND", LuaCommandBase)

function QueenWorldCupSearchCommand:create(name)
    local ret = QueenWorldCupSearchCommand.new()
    ret:initWithName(QUEENWORLDCUP_SEARCH_COMMAND)
    ret:putParam("name", CCString:create(name))
    return ret
end

function QueenWorldCupSearchCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("QueenWorldCupSearchCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("QueenWorldCupRemoveWait")
        return tbl
    end

    QueenWorldCupController.getInstance():parseDataBack(QUEENWORLDCUPCMD.SEARCH, tbl)
    return true
end
----------------------------------------------------------------------------------------

---------------------------3.分页查询--------------------------------------------------
local QUEENWORLDCUP_PAGE_COMMAND = "crossteam.page"
local QueenWorldCupPageCommand = class("QUEENWORLDCUP_PAGE_COMMAND", LuaCommandBase)

function QueenWorldCupPageCommand:create(page)
    local ret = QueenWorldCupPageCommand.new()
    ret:initWithName(QUEENWORLDCUP_PAGE_COMMAND)
    ret:putParam("page", CCInteger:create(page))
    return ret
end

function QueenWorldCupPageCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("QueenWorldCupPageCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("QueenWorldCupRemoveWait")
        return tbl
    end

    QueenWorldCupController.getInstance():parseDataBack(QUEENWORLDCUPCMD.PAGE, tbl)
    return true
end
---------------------------------------------------------

---------------------------4.创建队伍---------------------------
local QUEENWORLDCUP_CREATE_COMMAND = "crossteam.create"
local QueenWorldCupCreateCommand = class("QUEENWORLDCUP_CREATE_COMMAND", LuaCommandBase)

function QueenWorldCupCreateCommand:create(name)
    local ret = QueenWorldCupCreateCommand.new()
    ret:initWithName(QUEENWORLDCUP_CREATE_COMMAND)
    ret:putParam("name", CCString:create(name))
    return ret
end

function QueenWorldCupCreateCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("QueenWorldCupCreateCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("QueenWorldCupRemoveWait")
        return tbl
    end

    QueenWorldCupController.getInstance():parseDataBack(QUEENWORLDCUPCMD.CREATE, tbl)
    return true
end
---------------------------------------------------------

---------------------------5.申请队伍---------------------------
local QUEENWORLDCUP_APPLY_COMMAND = "crossteam.apply"
local QueenWorldCupApplyCommand = class("QUEENWORLDCUP_APPLY_COMMAND", LuaCommandBase)

function QueenWorldCupApplyCommand:create(teamUUID)
    local ret = QueenWorldCupApplyCommand.new()
    ret:initWithName(QUEENWORLDCUP_APPLY_COMMAND)
    ret:putParam("teamUUID", CCString:create(teamUUID))
    return ret
end

function QueenWorldCupApplyCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("QueenWorldCupApplyCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("QueenWorldCupRemoveWait")
        return tbl
    end

    QueenWorldCupController.getInstance():parseDataBack(QUEENWORLDCUPCMD.APPLY, tbl)
    return true
end
---------------------------------------------------------

---------------------------6.撤销申请---------------------------
local QUEENWORLDCUP_DISAPPLY_COMMAND = "crossteam.disapply"
local QueenWorldCupDisapplyCommand = class("QUEENWORLDCUP_DISAPPLY_COMMAND", LuaCommandBase)

function QueenWorldCupDisapplyCommand:create(teamUUID)
    local ret = QueenWorldCupDisapplyCommand.new()
    ret:initWithName(QUEENWORLDCUP_DISAPPLY_COMMAND)
    ret:putParam("teamUUID", CCString:create(teamUUID))
    return ret
end

function QueenWorldCupDisapplyCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("QueenWorldCupDisapplyCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("QueenWorldCupRemoveWait")
        return tbl
    end

    QueenWorldCupController.getInstance():parseDataBack(QUEENWORLDCUPCMD.DISAPPLY, tbl)
    return true
end
---------------------------------------------------------

---------------------------7.同意申请---------------------------
local QUEENWORLDCUP_AGREE_COMMAND = "crossteam.agree"
local QueenWorldCupAgreeCommand = class("QUEENWORLDCUP_AGREE_COMMAND", LuaCommandBase)

function QueenWorldCupAgreeCommand:create(teamUUID, agreeUid)
    local ret = QueenWorldCupAgreeCommand.new()
    ret:initWithName(QUEENWORLDCUP_AGREE_COMMAND)
    ret:putParam("teamUUID", CCString:create(teamUUID))
    ret:putParam("agreeUid", CCString:create(agreeUid))
    return ret
end

function QueenWorldCupAgreeCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("QueenWorldCupAgreeCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("QueenWorldCupRemoveWait")
        return tbl
    end

    QueenWorldCupController.getInstance():parseDataBack(QUEENWORLDCUPCMD.AGREE, tbl)
    return true
end
---------------------------------------------------------

---------------------------8.拒绝申请----------------------------
local QUEENWORLDCUP_DISAGREE_COMMAND = "crossteam.disagree"
local QueenWorldCupDisagreeCommand = class("QUEENWORLDCUP_DISAGREE_COMMAND", LuaCommandBase)

function QueenWorldCupDisagreeCommand:create(teamUUID, disAgreeUid)
    local ret = QueenWorldCupDisagreeCommand.new()
    ret:initWithName(QUEENWORLDCUP_DISAGREE_COMMAND)
    ret:putParam("teamUUID", CCString:create(teamUUID))
    ret:putParam("disAgreeUid", CCString:create(disAgreeUid))
    return ret
end

function QueenWorldCupDisagreeCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("QueenWorldCupDisagreeCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("QueenWorldCupRemoveWait")
        return tbl
    end

    QueenWorldCupController.getInstance():parseDataBack(QUEENWORLDCUPCMD.DISAGREE, tbl)
    return true
end
---------------------------------------------------------

-------------------------9.退出组队--------------------------------------
local QUEENWORLDCUP_QUIT_COMMAND = "crossteam.quit"
local QueenWorldCupQuitCommand = class("QUEENWORLDCUP_QUIT_COMMAND", LuaCommandBase)

function QueenWorldCupQuitCommand:create(teamUUID)
    local ret = QueenWorldCupQuitCommand.new()
    ret:initWithName(QUEENWORLDCUP_QUIT_COMMAND)
    ret:putParam("teamUUID", CCString:create(teamUUID))
    return ret
end

function QueenWorldCupQuitCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("QueenWorldCupQuitCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("QueenWorldCupRemoveWait")
        return tbl
    end

    QueenWorldCupController.getInstance():parseDataBack(QUEENWORLDCUPCMD.QUIT, tbl)
    return true
end
-----------------------------------------------------------------

-----------------------10.转让队长-----------------------------
local QUEENWORLDCUP_TRANSFER_COMMAND = "crossteam.transfer"
local QueenWorldCupTransferCommand = class("QUEENWORLDCUP_TRANSFER_COMMAND", LuaCommandBase)

function QueenWorldCupTransferCommand:create(teamUUID, transferUid)
    local ret = QueenWorldCupTransferCommand.new()
    ret:initWithName(QUEENWORLDCUP_TRANSFER_COMMAND)
    ret:putParam("teamUUID", CCString:create(teamUUID))
    ret:putParam("transferUid", CCString:create(transferUid))
    return ret
end

function QueenWorldCupTransferCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("QueenWorldCupTransferCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("QueenWorldCupRemoveWait")
        return tbl
    end

    QueenWorldCupController.getInstance():parseDataBack(QUEENWORLDCUPCMD.TRANSFER, tbl)
    return true
end
-----------------------------------------------------------------

---------------------11.移除队员-------------------------------------
local QUEENWORLDCUP_REMOVE_COMMAND = "crossteam.remove"
local QueenWorldCupRemoveCommand = class("QUEENWORLDCUP_REMOVE_COMMAND", LuaCommandBase)

function QueenWorldCupRemoveCommand:create(teamUUID, removeUid)
    local ret = QueenWorldCupRemoveCommand.new()
    ret:initWithName(QUEENWORLDCUP_REMOVE_COMMAND)
    ret:putParam("teamUUID", CCString:create(teamUUID))
    ret:putParam("removeUid", CCString:create(removeUid))
    return ret
end

function QueenWorldCupRemoveCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("QueenWorldCupRemoveCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("QueenWorldCupRemoveWait")
        return tbl
    end

    QueenWorldCupController.getInstance():parseDataBack(QUEENWORLDCUPCMD.REMOVE, tbl)
    return true
end
-----------------------------------------------------------------

------------------------12.更改队名-------------------------------------
local QUEENWORLDCUP_RENAME_COMMAND = "crossteam.rename"
local QueenWorldCupRenameCommand = class("QUEENWORLDCUP_RENAME_COMMAND", LuaCommandBase)

function QueenWorldCupRenameCommand:create(teamUUID, removeUid)
    local ret = QueenWorldCupRenameCommand.new()
    ret:initWithName(QUEENWORLDCUP_RENAME_COMMAND)
    ret:putParam("teamUUID", CCString:create(teamUUID))
    ret:putParam("newName", CCString:create(newName))
    return ret
end

function QueenWorldCupRenameCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("QueenWorldCupRenameCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("QueenWorldCupRemoveWait")
        return tbl
    end

    QueenWorldCupController.getInstance():parseDataBack(QUEENWORLDCUPCMD.RENAME, tbl)
    return true
end
-----------------------------------------------------------------

------------------------13.队伍信息-------------------------------------
local QUEENWORLDCUP_TEAMINFO_COMMAND = "crossteam.teaminfo"
local QueenWorldCupTeamInfoCommand = class("QUEENWORLDCUP_TEAMINFO_COMMAND", LuaCommandBase)

function QueenWorldCupTeamInfoCommand:create(teamUUID)
    local ret = QueenWorldCupTeamInfoCommand.new()
    ret:initWithName(QUEENWORLDCUP_TEAMINFO_COMMAND)
    ret:putParam("teamUUID", CCString:create(teamUUID))
    return ret
end

function QueenWorldCupTeamInfoCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("QueenWorldCupTeamInfoCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("QueenWorldCupRemoveWait")
        return tbl
    end

    QueenWorldCupController.getInstance():parseDataBack(QUEENWORLDCUPCMD.TEAMINFO, tbl)
    return true
end
-----------------------------------------------------------------

------------------------14.我的申请-------------------------------------
local QUEENWORLDCUP_MYAPPLY_COMMAND = "crossteam.myapply"
local QueenWorldCupMyApplyCommand = class("QUEENWORLDCUP_MYAPPLY_COMMAND", LuaCommandBase)

function QueenWorldCupMyApplyCommand:create(teamUUID, removeUid)
    local ret = QueenWorldCupMyApplyCommand.new()
    ret:initWithName(QUEENWORLDCUP_MYAPPLY_COMMAND)
    return ret
end

function QueenWorldCupMyApplyCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("QueenWorldCupMyApplyCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("QueenWorldCupRemoveWait")
        return tbl
    end

    QueenWorldCupController.getInstance():parseDataBack(QUEENWORLDCUPCMD.MYAPPLY, tbl)
    return true
end
-----------------------------------------------------------------
function QueenWorldCupController.getInstance()
    if not _QueenWorldCupController_ then
        _QueenWorldCupController_ = QueenWorldCupController.new()
    end
    return _QueenWorldCupController_
end

function QueenWorldCupController:ctor()
    self.m_clientData = {} -- 客户端配置数据
    self.m_myApplyTeamList = {} -- 自己申请的队伍列表
    self.m_allTeamList = {} -- 所有组队列表
    self.m_searchTeamList = {} -- 搜索队伍列表
    self.m_ownTeamData = {} -- 自己所在队伍成员信息
    self.m_otherTeamData = {} -- 加入前查看队伍成员信息
    self.m_nowTeamStatus = 1
    self.m_curStateData = {}
end

function QueenWorldCupController:purge()
	self.m_clientData = nil
    self.m_myApplyTeamList = nil
    self.m_allTeamList = nil
    self.m_searchTeamList = nil
    self.m_ownTeamData = nil
    self.m_otherTeamData = nil
end

-- 获取客户端配置
function QueenWorldCupController:getClientConfig()
    self.m_clientData = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("worldCup_queen_cycle")
    if xmlData then
        for k,v in pairs(xmlData) do
            local oneData = {}
            oneData.id = v.id
            oneData.type = v.type
            oneData.new_date = v.new_date or ""
            oneData.end_date = v.end_date or ""
            oneData.picArr = {}
            oneData.goodsArr = {}
            oneData.skinPic = ""
            oneData.skinName = ""
            oneData.access_way = v.access_way or ""
            if v.pic then
                oneData.picArr = string.split(v.pic, ";")
            end
            if v.goodid then
                oneData.goodsArr = string.split(v.goodid, "|")
            end
            if v.skin then
                local skinArr = string.split(v.skin, ";")
                oneData.skinPic = skinArr[1]
                oneData.skinName = skinArr[2]
            end
            oneData.reward = v.reward or nil
            self.m_clientData["tab" .. tostring(v.type)] = oneData
        end
    end
end

-- 请求命令
function QueenWorldCupController:requestData(type, params)
    local reqCmd = nil
    if type == QUEENWORLDCUPCMD.INFO then 
        reqCmd = QueenWorldCupInfoCommand:create()
    elseif type == QUEENWORLDCUPCMD.SEARCH then
        reqCmd = QueenWorldCupSearchCommand:create(params.name)
    elseif type == QUEENWORLDCUPCMD.PAGE then
        reqCmd = QueenWorldCupPageCommand:create(params.page)
    elseif type == QUEENWORLDCUPCMD.CREATE then
        reqCmd = QueenWorldCupCreateCommand:create(params.name)
    elseif type == QUEENWORLDCUPCMD.APPLY then
        reqCmd = QueenWorldCupApplyCommand:create(params.teamUUID)
    elseif type == QUEENWORLDCUPCMD.DISAPPLY then
        reqCmd = QueenWorldCupSearchCommand:create(params.teamUUID)
    elseif type == QUEENWORLDCUPCMD.AGREE then
        reqCmd = QueenWorldCupAgreeCommand:create(params.teamUUID, params.agreeUid)
    elseif type == QUEENWORLDCUPCMD.DISAGREE then
        reqCmd = QueenWorldCupDisagreeCommand:create(params.teamUUID, params.disAgreeUid)
    elseif type == QUEENWORLDCUPCMD.QUIT then
        reqCmd = QueenWorldCupQuitCommand:create(params.teamUUID)
    elseif type == QUEENWORLDCUPCMD.TRANSFER then
        reqCmd = QueenWorldCupTransferCommand:create(params.teamUUID, params.transferUid)
    elseif type == QUEENWORLDCUPCMD.REMOVE then
        reqCmd = QueenWorldCupRemoveCommand:create(params.teamUUID, params.removeUid)
    elseif type == QUEENWORLDCUPCMD.RENAME then
        reqCmd = QueenWorldCupRenameCommand:create(params.teamUUID, params.newName)
    elseif type == QUEENWORLDCUPCMD.TEAMINFO then
        reqCmd = QueenWorldCupTeamInfoCommand:create(params.teamUUID)
    elseif type == QUEENWORLDCUPCMD.MYAPPLY then
        reqCmd = QueenWorldCupMyApplyCommand:create()
    else

    end
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

-- 解析数据
function QueenWorldCupController:parseDataBack(type, tbl) 
    dump(tbl, "QueenWorldCupController:parseDataBack-" .. type)
    if type == QUEENWORLDCUPCMD.INFO 
        or type == QUEENWORLDCUPCMD.SEARCH 
        or type == QUEENWORLDCUPCMD.PAGE 
        or type == QUEENWORLDCUPCMD.TEAMINFO
        or type == QUEENWORLDCUPCMD.MYAPPLY then 
        self:parseTeamData(type, tbl)
    else
        self:requestData(QUEENWORLDCUPCMD.INFO)
    end
end

-- 解析队伍信息
function QueenWorldCupController:parseTeamData(type, tbl)
    if not tbl.crossteam and not tbl.t_arrays then
        if type == QUEENWORLDCUPCMD.INFO then
            self.m_nowTeamStatus = QUEENWORLDCUPTEAMSTATUS.NOTEAM
        end
    else
        if tbl.crossteam then -- 队伍信息
            local teaminfo = {
                tuuid = tbl.crossteam.tuuid,
                tname = tbl.crossteam.tname,
                country = tbl.crossteam.country,
                createTime = tbl.crossteam.createTime,
                maxNum = 40,
                members = {},
                approve = {}
            }

            if tbl.crossteam.members then
                for k, v in pairs (tbl.crossteam.members) do
                    local memberData = v
                    if k == 1 then --数组第一个人是队长
                        memberData.leader = 1
                        if v.uid == utils.getSelfUid() then
                            self.m_nowTeamStatus = QUEENWORLDCUPTEAMSTATUS.LEADER
                        end
                    end
                    table.insert( teaminfo.members, #teaminfo.members + 1, memberData )
                end
            end 

            if tbl.crossteam.approve then
                teaminfo.approve = tbl.crossteam.approve
            end
            if type == QUEENWORLDCUPCMD.INFO then
                self.m_ownTeamData = teaminfo
                self.m_nowTeamStatus = QUEENWORLDCUPTEAMSTATUS.NOTLEADER
            elseif type == QUEENWORLDCUPCMD.TEAMINFO then
                self.m_otherTeamData = teaminfo
            end
        elseif tbl.t_arrays then -- 队伍列表
            if type == QUEENWORLDCUPCMD.INFO then
                self.m_allTeamList = self:insertTeamListWithType(tbl.t_arrays, QUEENWORLDCUPTEAMCELLTYPE.INFO)
                self.m_nowTeamStatus = QUEENWORLDCUPTEAMSTATUS.NOTEAM
            elseif type == QUEENWORLDCUPCMD.SEARCH then
                self.m_searchTeamList = self:insertTeamListWithType(tbl.t_arrays, QUEENWORLDCUPTEAMCELLTYPE.INFO)
            elseif type == QUEENWORLDCUPCMD.PAGE then
                for k,v in pairs(self:insertTeamListWithType(tbl.t_arrays, QUEENWORLDCUPTEAMCELLTYPE.INFO)) do
                    table.insert( self.m_allTeamList, #self.m_allTeamList + 1, v )
                end
            elseif type == QUEENWORLDCUPCMD.MYAPPLY then
                self.m_myApplyTeamList = self:insertTeamListWithType(tbl.t_arrays, QUEENWORLDCUPTEAMCELLTYPE.APPLY)
            end
        end
    end
    CCSafeNotificationCenter:postNotification("QUEENWORLDCUP_INFO_COMMAND")
end

-- 队伍列表区分类型
function QueenWorldCupController:insertTeamListWithType(teamArr, type)
    for k, v in pairs (teamArr) do
        v.cellType = type
    end 
    return teamArr
end

-- 处理C++调用
function QueenWorldCupController:fireEventRef(key, dict)
	Dprint("QueenWorldCupController:fireEvenntRef key=" .. key)
	if key == "openUI" then
		CCLoadSprite:call("loadDynamicResourceByName", "TrainingTroop_face")
		local view = Drequire("game.QueenWorldCup.QueenWorldCupView"):create()
        PopupViewController:addPopupInView(view)
	elseif key == "isOpen" then
		if self:isOpen() then
			dict:setObject(CCString:create("1"), "state")
		else
			dict:setObject(CCString:create("0"), "state")
		end
	else
	end
end

-- 是否开启
function QueenWorldCupController:isOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("WorldCup_entrance") and self:isActShowInLv() then
        return true
		-- local obj = ActivityController:call("getActObj", "57451")
		-- local nowtime = tonumber(GlobalData:call("getWorldTime"))
		-- if obj then
		-- 	local sT = tonumber(obj:getProperty("startTime"))
		-- 	local eT = tonumber(obj:getProperty("endTime"))
		-- 	if nowtime >= sT and nowtime < eT then
		-- 		return true
		-- 	end
		-- end
	end
	return false
end

-- 限制等级  
function QueenWorldCupController:isActShowInLv()
    local mainCityLv = atoi(FunBuildController:call("getMainCityLv"))
    mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")

    local can_show = true
    local show_level = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600005", "show_level"))
    if mainCityLv < show_level then
        can_show = false
    end
    return can_show
end

-- 创建NPC
function QueenWorldCupController:createNpc()
	return Drequire("game.QueenWorldCup.QueenWorldCupNpc").create()
end

-- 获取npc的坐标和缩放倍数
function QueenWorldCupController:getNpcData()
	local _x = -100
	local _y = -100

	local _raceType = CCCommonUtilsForLua:call("RACETYPE")
	local _pos = nil
	if _raceType == RACE_TYPE_LONG_YI then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600005", "npc_position_longyi") 
	elseif _raceType == RACE_TYPE_WEI_JING then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600005", "npc_position_weijing") 
	elseif _raceType == RACE_TYPE_DA_HE then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600005", "npc_position_dahe") 
	elseif _raceType == RACE_TYPE_HUA_XIA then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600005", "npc_position_huaxia") 
    elseif _raceType == RACE_TYPE_ARAB then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600005", "npc_position_arab") 
    end
    
    local posArr = {"920,1508", "370,1180", "1207,1091", "1268,1186", "477, 935"}
    if _pos == "" then
        _pos = posArr[_raceType + 1]
    end

	if _pos then
		local _xy = string.split(_pos, ",")
		_x = tonumber(_xy[1]) or 0
		_y = tonumber(_xy[2]) or 0
	end

	local _xmlScale = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600005", "scale")
	local _scale = tonumber(_xmlScale) or 1

	local _xmlDynamicRes = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600005", "dynamicRes")
    local _dynamicRes = "Npc_Angel_face"
	return {x = _x, y = _y, scale = _scale, dynamicRes = _dynamicRes}
end

-- 设置当前阶段数据
function QueenWorldCupController:setCurStateData(urlKey, btnTxt)
    self.m_curStateData.urlKey = urlKey
    self.m_curStateData.btnTxt = btnTxt
end

function QueenWorldCupController:createBubble()
	-- 头顶气泡
	CCLoadSprite:call("loadDynamicResourceByName", "QueenWorldCup_face")
	local bubbleBg = cc.Sprite:create()
	if bubbleBg then
		bubbleBg:setScale(0.8)
		bubbleBg:setPosition(cc.p(-40, 100))

		local bubbleIcon = CCLoadSprite:createSprite("girlCupCrown.png")
		bubbleIcon:setPosition(cc.p(64, 66))
		bubbleBg:addChild(bubbleIcon)
		bubbleBg:setAnchorPoint(cc.p(0.5, 0))
		bubbleBg:stopAllActions()
		local _rt0 = cc.RotateTo:create(0.01, 0)
		local _rt1 = cc.RotateBy:create(0.1, 15)
		local _rt2 = cc.RotateBy:create(0.1, -30)
		local _rt3 = cc.RotateBy:create(0.1, 22)
		local _rt4 = cc.RotateBy:create(0.1, -14)
		local _rt5 = cc.RotateBy:create(0.1, 7)
		local _dt = cc.DelayTime:create(3)
		local _seq = cc.Sequence:create(_rt0, _rt1, _rt2, _rt3, _rt4, _rt5, _dt)
        bubbleBg:runAction(cc.RepeatForever:create(_seq))
        
        return bubbleBg, bubbleIcon
    end
    
    return bubbleBg, bubbleBg
end

return QueenWorldCupController
