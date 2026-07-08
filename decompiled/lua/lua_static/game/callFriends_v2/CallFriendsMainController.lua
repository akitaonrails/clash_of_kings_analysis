--@Description: 新召回活动主界面显示逻辑控制类
--@Author: HanXiaoQiang
--@Date: 2020-04-21 11:49:51
--@LastEditTime: 2020-04-21 11:49:56
--@LastEditors: HanXiaoQiang

local CallFriendsMainController = class("CallFriendsMainController")
local __instance = nil

local CALL_FRIENDS_V2_FUN_ON = "callOfCOK"--召回活动总开关
local CALL_FRIENDS_V2_ACT_ID = "57540" --总召回活动id

--主题界面的通知
CALL_FRIENDS_MAIN_NOTIFI = {
    UPDATE_RED = "msg.callFriends.update.redNum", --更新小红点
    JUMP_BY_TYPE = "msg.callFriends.jumpView",--跳转到某类型功能界面
    REFRESH_VIEW = "msg.callFriends.refreshMainView", --刷新主界面
}

--活动资源
CALL_FRIENDS_V2_RES = {
    MAIN = "callFriends_v2_face", --icon,界面广告图等静态资源放这里
}

--活动type对应controller,key:type
local ActType2File = {
    [1] = {file = "game.callFriends_v2.inviteFriends.InviteFriendsController"} --招募
    ,[2] = {file = "game.callFriends_v2.inviteGetReward.InviteGetRewardController"} --兑换奖励
    ,[3] = {file = "game.callFriends_v2.inviteMission.InviteJuniorMissionController"} --回流任务
    ,[4] = {file = "game.callFriends_v2.inviteMission.InviteSeniorMissionController"} --进阶任务
    ,[5] = {file = "game.callFriends_v2.myYearBook.InviteYearBookController"}--我的年鉴
    ,[6] = {file = "game.callFriends_v2.inviteLibao.InviteLibaoController"} --新召回礼包
}

local MissionStateCommand = class("MissionStateCommand",LuaCommandBase)
function MissionStateCommand:create()
    local cmd = MissionStateCommand.new()
    cmd:initWithName("callofcok.login")
    return cmd
end
function MissionStateCommand:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if tbl.taskEnd then
        local juniorCtl = require("game.callFriends_v2.inviteMission.InviteJuniorMissionController"):getInstance()
        local seniorCtl = require("game.callFriends_v2.inviteMission.InviteSeniorMissionController"):getInstance()
        juniorCtl:setTaskEndTime(tonumber(tbl.taskEnd))
        seniorCtl:setTaskEndTime(tonumber(tbl.taskEnd))
    end
    if tbl.isReturn then
        local yearbookCtl = require("game.callFriends_v2.myYearBook.InviteYearBookController"):getInstance()
        yearbookCtl:setIsReturn(atoi(tbl.isReturn)==1)
        local ctl = require("game.callFriends_v2.inviteFriends.InviteFriendsController"):getInstance()
        ctl:setUserType(tonumber(tbl.isReturn))
    end
    if tbl.fisrtReturn and atoi(tbl.fisrtReturn) == 1 then
        CallFriendsMainController:getInstance():sendMessageToChat()
    end
    if tbl.call_max_num then
        local ctl = require("game.callFriends_v2.inviteFriends.InviteFriendsController"):getInstance()
        ctl:setCallMaxNum(atoi(tbl.call_max_num))
    end
    CallFriendsMainController:getInstance()._initCellData = false
    CCSafeNotificationCenter:postNotification(CALL_FRIENDS_MAIN_NOTIFI.REFRESH_VIEW)
    return true
end

function CallFriendsMainController:getInstance()
    if __instance == nil then
        __instance = CallFriendsMainController.new()
    end
    return __instance
end

function CallFriendsMainController:purgeData()
    for k,v in pairs(self._cellTVData) do
        v:purge()
    end
    __instance = nil
end

function CallFriendsMainController:ctor()
    self._initCellData = false
    self._cellTVData = {} --要显示的列表控制类集合
end

function CallFriendsMainController:initData( )
    if self:isOpen() then
        self:reqMissionState()

        local _icon_cfg = { iconName = "game.callFriends_v2.CallFriendsIcon", iconType = 2, order = 2.2 }
        UiCompoentControoller.getIconEvent():emit({icon_cfg = _icon_cfg, eventType = "create"})
    end
end

--@description:判断召回活动是否开启 
--@param : nil
--@return: bool
function CallFriendsMainController:isOpen( )
    local result = false
    if CCCommonUtilsForLua:isFunOpenByKey(CALL_FRIENDS_V2_FUN_ON) then
		local act = ActivityController:call("getInstance"):call("getActObj", CALL_FRIENDS_V2_ACT_ID)
		if act then
			local time = getWorldTime()
			local endTime = tonumber(act:getProperty("endTime"))
			local startTime = tonumber(act:getProperty("startTime"))
	        if endTime > time and startTime <= time then
	        	result = true
	        end
		end
    end
    return result
end

--@description: 初始化子页面数据
--@param : nil
--@return: nil
function CallFriendsMainController:initCellData()
    self._cellTVData = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("new_lucky_return")    
    for k,v in pairs(xmlData or {}) do
        local type = tonumber(v.type) or nil
        if type and ActType2File[type] then
            local obj = require(ActType2File[type].file):getInstance()          
            obj:parseData(v)
            --先不判断开关
            if obj:checkOpen() then
                table.insert(self._cellTVData,obj)
            end                        
        end                
    end
    table.sort(self._cellTVData,function(a,b)
        if a:getOrder() == b:getOrder() then
            return a:getObjType() < b:getObjType()
        else
            return a:getOrder() < b:getOrder()
        end
    end)
    for k,v in ipairs(self._cellTVData) do
        v:setIndex(k)        
    end
    self._initCellData = true
end

--@description: 获取主界面上列表数据
--@param : nil
--@return: table
function CallFriendsMainController:getShowCellTVData()
    if not self._initCellData then
        self:initCellData()
    end
    return self._cellTVData
end

--@description: 返回小红点数量
--@param : type or nil
--@return: number
function CallFriendsMainController:getRedDotNum(type)
    --获取某一类型页面的小红点数量
    if nil ~= type then
        if nil == ActType2File[type] then
            dump("CallFriendsMainController:getRedDotNum check type!!!!")
            return 0
        end
        local ctl = require(ActType2File[type].file):getInstance()
        return ctl:getRedDotNum()
    end
    local count = 0
    for index, ctl in pairs(self._cellTVData) do
        count = count + ctl:getRedDotNum()
    end
    return count
end

--@description: 删除列表中某项活动数据类
--@param : string 活动type
--@return: nil
function CallFriendsMainController:removeActDataByType(type)
    local index = nil
    for k,v in pairs(self._cellTVData) do
        if v:getObjType() == type then
            index = k
            break
        end
    end
    if index then
        table.remove(self._cellTVData,index)
    end
end

--@description:登录后第一次请求，判断任务系统是否已开启 
--@param : nil
--@return: nil
function CallFriendsMainController:reqMissionState( )    
    local cmd = MissionStateCommand:create()
    cmd:send()
end

--@description: 回归玩家回流后向国家和联盟频道发送消息
--@param : nil
--@return: nil
function CallFriendsMainController:sendMessageToChat( )
    local function handleMessage(type,id,dialogId)
        local tData = {
            channelType = type, --频道
            channelId = id, --id
            content = dialogId,
            post = 39,
            extra = 
            {
                sourceType = 1,
                isShowHorn = 0,
                isSelfCanClick = 0,
                recordClickStatu = 0,                
                contentInfo = 
                {
                    contentType = 2,
                    textColor = "#b5602d",
                }
            }
        }
        require("game.controller.ChatSharedController").onSharedChatDialogV2019(tData)
    end
    local countryStr = CCCommonUtilsForLua:getPropByIdGroup("data_config", "new_luck_return", "k3")--国家随机聊天内容
    local allianceStr = CCCommonUtilsForLua:getPropByIdGroup("data_config", "new_luck_return", "k2")--联盟随机聊天内容
    if not string.isNilOrEmpty(countryStr) then
        local messageTbl = string.split(countryStr,";")
        local index = math.random(1,#messageTbl)
        handleMessage(0,PlayerInfoController:getSelfServerId(),messageTbl[index])
    end
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    if not string.isNilOrEmpty(allianceStr) and playerInfo and playerInfo:call("isInAlliance") then
        local messageTbl = string.split(allianceStr,";")
        local index = math.random(1,#messageTbl)
        handleMessage(1,playerInfo:call("getAllianceId"),messageTbl[index])
    end
end

return CallFriendsMainController