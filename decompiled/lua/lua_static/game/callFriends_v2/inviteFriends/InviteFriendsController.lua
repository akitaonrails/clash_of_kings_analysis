--@Description: 召回活动数据类
--@Author: HanXiaoQiang
--@Date: 2020-04-21 16:00:49
--@LastEditTime: 2020-04-21 16:00:54
--@LastEditors: HanXiaoQiang
local superClass = require("game.callFriends_v2.CallFriendsTemplateController")
local InviteFriendsController = class("InviteFriendsController",superClass)
local _instance = nil

INVITE_FRIENDS_NOTIFI = {
    UPDATE_VIEW = "msg.callFriends.inviteView.update", --邀请界面刷新数据
}
INVITE_FRIENDS_COMMAND = {
    BASE_DATA = "callofcok.info",               --请求界面基础协议
    DO_BIND = "callofcok.binding",              --请求绑定，参数邀请码
    DO_GIFT = "callofcok.gift",                 --请求赠送礼物
    DO_GET_PROGRESS = "callofcok.process",     --请求获取积分进度条奖励
    INVITE_DATA = "callofcok.list",             --请求邀请列表数据
    DO_INVITE = "callofcok.calling",            --请求邀请，参数 "uid|uid|uid..."
}
local ActivityUser = 0 --活跃玩家
local BackUser = 1  --回归玩家
function InviteFriendsController:getInstance()
    if _instance == nil then
        _instance = InviteFriendsController.new()
    end
    return _instance
end


function InviteFriendsController:ctor()    
    self.super:ctor()
    CC_SYNTHESIZE(self, "userType", "UserType", -1)                     --玩家类型 0-活跃 1-回归
    CC_SYNTHESIZE(self, "currentScore", "CurrentScore", 0)              --本期积分
    CC_SYNTHESIZE(self, "totalScore", "TotalScore", 0)                  --本期积分
    CC_SYNTHESIZE(self, "myCode", "MyCode", "")                         --我的对外邀请码
    CC_SYNTHESIZE(self,"binCode","BindCode","")                         --我绑定的邀请码
    CC_SYNTHESIZE(self,"bindPlayerList","BindPlayerList",{})            --当前绑定的玩家列表
    CC_SYNTHESIZE(self,"progressData","ProgressData",{})                --当前积分数据
    CC_SYNTHESIZE(self,"inviteAllyList","InviteAllyList",{})            --当前可以邀请的联盟玩家列表
    CC_SYNTHESIZE(self,"inviteFriendsList","InviteFriendsList",{})      --当前可以邀请的好友列表
    CC_SYNTHESIZE(self,"inviteDayFlag","InviteDayFlag","")              --今天是否发起过邀请
    CC_SYNTHESIZE(self,"inviteDayRewardId","InviteDayRewardId","")      --今天首次邀请的奖励
    CC_SYNTHESIZE(self,"maxScore","MaxScore",1000000)                   --积分进度最大积分
    CC_SYNTHESIZE(self,"callMaxNum", "CallMaxNum", 0)                   --今日最大可邀请人数
end

function InviteFriendsController:purge()
    self.super:purge()
    _instance = nil
end

function InviteFriendsController:checkOpen( )
    return self._isOpen
end

--邀请好友信息面板界面
function InviteFriendsController:createView(viewSize)
    local view = Drequire("game.callFriends_v2.inviteFriends.InviteFriendsView"):create(viewSize)
    if view then
        return view
    end
end
--打开邀请好友列表界面
function InviteFriendsController:openFriendsListView()
    local view = Drequire("game.callFriends_v2.inviteFriends.InviteFriendsListView"):create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end

--请求界面信息
function InviteFriendsController:reqBaseData()
    utils.requestServer(INVITE_FRIENDS_COMMAND.BASE_DATA, {}, nil, function(data)
        self:parseBaseData(data)
        CCSafeNotificationCenter:postNotification(INVITE_FRIENDS_NOTIFI.UPDATE_VIEW)      
    end)
end

 --解析数据
function InviteFriendsController:parseBaseData(data)    
    if data.score then
        self:setCurrentScore(tonumber(data.score))
    end

    if data.sumScore then
        self:setTotalScore(tonumber(data.sumScore))
    end

    if data.isReturn then
        self:setUserType(tonumber(data.isReturn))
    end

    if data.mycode then
        self:setMyCode(data.mycode)
    end

    if data.callerCode then
        self:setBindCode(data.callerCode)
    end

    if data.bindedAry then
        self:setBindPlayerList(data.bindedAry)
    end

    if data.maxScore then
        self:setMaxScore(tonumber(data.maxScore))
    end

    --积分进度条奖励，数据处理
    if data.processReward then
        local progressData = {}
        local _process = self:getTotalScore()
        for k,v in ipairs(data.processReward or {}) do              
            local _targetNum = tonumber(v.score)
            local _state = 0        
            if atoi(v.rewarded) == 1 then
                _state = "1"
            else
                _state = _process >= _targetNum and "2" or "0"
            end
            local _rewardId = v.rewardid
            local _rewardIndex = v.index
            table.insert(progressData,{
                reward = _rewardId, 
                state = _state, 
                target = _targetNum, 
                rewardIndex = _rewardIndex, 
                curPro = _process, 
                maxPro = self:getMaxScore()
            })
        end
        local function sortfunc(a,b)
            return tonumber(a.target) < tonumber(b.target) 
        end
    
        if progressData and #(progressData) > 0 then
            table.sort(progressData, sortfunc)
            local len = #(progressData)
            for i = 1, len do --插入bottom数据
                progressData[i].getRewardFunc = function()
                    self:reqGetProgressRwd(progressData[i].rewardIndex)
                end
                if i == 1 then
                    progressData[1].bottom = "0"
                else
                    progressData[i].bottom = progressData[i - 1].target
                end
            end
        end

        self:setProgressData(progressData)
    end

    --后端脏数据过滤
    local function filterUserdata(tableData)
        local t = {}
        for k,v in pairs(tableData or {}) do
            if atoi(v.offTime) == 0 or string.isNilOrEmpty(v.uid) then
                --filter
            else
                table.insert(t,v)
            end
        end
        return t
    end
    --我的盟友列表
    if data.aliAry then
        self:setInviteAllyList(filterUserdata(data.aliAry))
    end
    --好友列表
    if data.friAry then        
        self:setInviteFriendsList(filterUserdata(data.friAry))
    end

    if data.dailyRewarded then
        self:setInviteDayFlag(tonumber(data.dailyRewarded) == 1)
    end

    if data.dailyReward then
        self:setInviteDayRewardId(data.dailyReward)
    end
    self:handleInviteList(data)
    self:notifyUpdateRedNum()
end

--请求绑定
function InviteFriendsController:reqBindCommand(bindCode)
    if nil == bindCode or bindCode == "" then
        return
    end
    utils.requestServer(INVITE_FRIENDS_COMMAND.DO_BIND, {{"callercode", CCString:create(bindCode)} }, nil, function(data)
        require("game.callFriends_v2.CallFriendsMainController"):getInstance():reqMissionState()        
        self:parseBaseData(data)
        CCSafeNotificationCenter:postNotification(INVITE_FRIENDS_NOTIFI.UPDATE_VIEW)      
    end)
end

--请求赠送礼物
function InviteFriendsController:reqGift( uid )
    if nil == uid or uid == "" then
        return
    end
    utils.requestServer(INVITE_FRIENDS_COMMAND.DO_GIFT, {{"uid",CCString:create(uid)}}, nil, function(data)
        local array = self:getBindPlayerList()
        for k,v in pairs(array) do
            if v.uid == uid then
                v.gifted = "1"
                break
            end
        end        
        CCSafeNotificationCenter:postNotification(INVITE_FRIENDS_NOTIFI.UPDATE_VIEW)      
    end)
end

--请求获取进度条奖励
function InviteFriendsController:reqGetProgressRwd(index)
    utils.requestServer(INVITE_FRIENDS_COMMAND.DO_GET_PROGRESS, {{"index",CCInteger:create(tonumber(index))}}, nil, function(data)
        self:parseProgressRwd(data)
        CCSafeNotificationCenter:postNotification(INVITE_FRIENDS_NOTIFI.UPDATE_VIEW)      
    end)    
end

function InviteFriendsController:parseProgressRwd(data)
    -- dump(data,"hxq InviteFriendsController:parseProgressRwd data is ")
    local rewardArr = data.reward
    if rewardArr then
        GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(rewardArr), true)
    end
end

--请求邀请列表数据
function InviteFriendsController:reqInviteListData()
    utils.requestServer(INVITE_FRIENDS_COMMAND.INVITE_DATA, {}, nil, function(data)
        local myUid = PlayerInfoController:getUid()
        for k,v in ipairs(data.aliAry or {}) do
            if v.uid == myUid then
                table.remove(data.aliAry,k)
                break
            end
        end
        self:parseBaseData(data)
        CCSafeNotificationCenter:postNotification(INVITE_FRIENDS_NOTIFI.UPDATE_VIEW)      
    end)
end

--请求邀请
function InviteFriendsController:reqInvitePlayerByUids( uidTbl )
    if nil == uidTbl or type(uidTbl) ~= "table" or not next(uidTbl) then
        return
    end
    local uids = table.concat( uidTbl or {}, ";")
    utils.requestServer(INVITE_FRIENDS_COMMAND.DO_INVITE, {{"callingMeUids",CCString:create(uids)}}, nil, function(data) 
        self:parseBaseData(data)
        self:setInviteDayFlag(true)     
        CCSafeNotificationCenter:postNotification(INVITE_FRIENDS_NOTIFI.UPDATE_VIEW)      
        for _,uid in pairs(uidTbl) do
            --今日已达上限的人不再发送消息
            if not string.find(data.maxList,uid) then
                self:sendInviteMessageToChat(uid)
            end
        end
    end)
end

--处理邀请列表中数据，这部分服务器下发三个额外字符串，去处理inviteAllyList，和inviteFriendsList
--maxList-内是今日不能在邀请的列表
--calledList是已经绑定的列表
--sucList是“我”今日成功邀请的人
function InviteFriendsController:handleInviteList(data)
     --邀请列表中今日已被邀请满的列表,服务器处理起来影响性能，所以前端自己处理。。。
    if data.maxList then
        for k,uid in pairs(string.split(data.maxList,";")) do
            --盟友列表
            for index, ally in pairs(self:getInviteAllyList()) do
                if ally.uid == uid then
                    ally._state = 1
                end
            end
            --好友列表
            for index, firend in pairs(self:getInviteFriendsList()) do
                if firend.uid == uid then
                    firend._state = 1
                end
            end
        end        
    end
    --今日已经邀请了的，所以。。。没必要再被邀请了，同上，客户端自己处理
    if data.calledList then
        for k,uid in pairs(string.split(data.calledList,";")) do
            --盟友列表
            for index, ally in pairs(self:getInviteAllyList()) do
                if ally.uid == uid then                    
                    ally.haveCall = "1"
                end
            end
            --好友列表
            for index, firend in pairs(self:getInviteFriendsList()) do
                if firend.uid == uid then                    
                    ally.haveCall = "1"
                end
            end
        end        
    end

    --成功邀请的列表,同上
    if data.sucList then
        for k,uid in pairs(string.split(data.sucList,";")) do
            --盟友列表
            for index, ally in pairs(self:getInviteAllyList()) do
                if ally.uid == uid then
                    ally._state = 2
                end
            end
            --好友列表
            for index, firend in pairs(self:getInviteFriendsList()) do
                if firend.uid == uid then
                    firend._state = 2
                end
            end
        end        
    end
end

--处理小红点
function InviteFriendsController:getRedDotNum( )
    local count = 0
    for k, v in pairs(self:getProgressData()) do
        if v.state ~= "1" and v.curPro >= v.target then
            count = count + 1
        end
    end
    return count    
end

--发送邀请的聊天消息
function InviteFriendsController:sendInviteMessageToChat(toUid)    
    local param = {
        key = "NEW_INVITE_FRIENDS_CHAT",
        bindCode = self:getMyCode(),
        senderUid = PlayerInfoController:getUid(),
    }
    --回调参数
    local json = require("CommonLib.dkjson")
    local paramStr = json.encode(param)
    local tData = {
        channelType = 2,--私聊
        channelId = toUid,--目标玩家uid
        content = "45005614", --45005614=点击链接，与我绑定为战友,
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
                clickInfo =
                {
                    jumpType = 1,
                    param = paramStr,
                }                             
            }
        }
    }
    require("game.controller.ChatSharedController").onSharedChatDialogV2019(tData)
end
--处理聊天消息点击逻辑
function InviteFriendsController:handlerMessageClick(keyTbl)
    local mainCtl = require("game.callFriends_v2.CallFriendsMainController"):getInstance()
    if not mainCtl:isOpen() then
        LuaController:flyHint("", "", getLang("681296"))--681296=本次活动已结束
        return
    end
    --活跃玩家不能绑定别人
    if self:getUserType() ~= BackUser then
        LuaController:flyHint("", "", getLang("45005677"))
        return
    end
    -- dump(keyTbl,"hxq InviteFriendsController:handlerMessageClick")
    local json = require("CommonLib.dkjson")
    local paramStr = json.encode(keyTbl)
    local bindCode = keyTbl.bindCode
    if keyTbl.senderUid == PlayerInfoController:getUid() then
        --4250120=您不能绑定自己的其他账号
        LuaController:flyHint("", "", getLang("4250120"))
        return
    end
    if string.isNilOrEmpty(bindCode) or self:getMyCode() == bindCode then
        --682118=该邀请已经失效
        LuaController:flyHint("", "", getLang("682118"))
        return
    elseif self:getBindCode() ~= "" then
        --45005683=您已与其他玩家完成绑定
        LuaController:flyHint("", "", getLang("45005683"))
        return
    else
        self.cacheBindCode = bindCode --暂存一下聊天传过来的邀请码
        PopupViewController:call("forceClearAll", true)
        --打开第一个页面
        local view = Drequire("game.callFriends_v2.CallFriendsMainView"):create({type=1})
        if view then
            PopupViewController:addPopupInView(view)
        end
    end
end

return InviteFriendsController