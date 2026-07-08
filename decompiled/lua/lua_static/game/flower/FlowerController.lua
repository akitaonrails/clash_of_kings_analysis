--新版鲜花功能
local FlowerController = class("FlowerController")

local _FlowerInstance = nil

local FlowerActivityId = "57500"

----command-----
local MainDataCmd = class("MainDataCmd", LuaCommandBase)
function MainDataCmd.create()
    local cmd = MainDataCmd.new()
    cmd:initWithName("beautyGuard.getView")
    cmd:send()
end

function MainDataCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "MainDataCmd:handleReceive")
    require("game.flower.FlowerController").getInstance():parseData(tbl)
    return true
end

local LocalDataCmd = class("LocalDataCmd", LuaCommandBase)
function LocalDataCmd.create()
    local cmd = LocalDataCmd.new()
    cmd:initWithName("beautyGuard.getLocalHomeView")
    cmd:send()
end

function LocalDataCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    require("game.flower.FlowerController").getInstance():parseData(tbl)
    return true
end

local GetRewardCmd = class("GetRewardCmd", LuaCommandBase)
function GetRewardCmd.create(target_id)
    local cmd = GetRewardCmd.new()
    cmd:initWithName("beautyGuard.reward")
    cmd:putParam("target_id", CCString:create(target_id))
    cmd:send()
end

function GetRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end

    if tbl.reward then
		local allRewards = {}
		for k, v in pairs(tbl.reward) do
            table.insert(allRewards, v)
		end
		createTableFlyReward(allRewards, false)
    end

    return true
end

local SendFlowerCmd = class("SendFlowerCmd", LuaCommandBase)
function SendFlowerCmd.create(uid, itemId, count, useGold)
    local cmd = SendFlowerCmd.new()
    cmd:initWithName("beautyGuard.send")
    cmd:putParam("targetUid", CCString:create(uid))
    cmd:putParam("itemId", CCString:create(itemId))
    cmd:putParam("count", CCInteger:create(count))
    cmd:putParam("goldBuyItem", CCBool:create(useGold))
    cmd.itemId = itemId
    cmd.count = count
    cmd.useGold = useGold
    cmd:send() 
end

function SendFlowerCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "SendFlowerCmd:handleReceive")

    if tbl.gold then
        GlobalData:call("getPlayerInfo"):setProperty("gold", atoi(tbl.gold))
		CCSafeNotificationCenter:call("postNotification", "city_resources_update")
    end

    if tbl.itemObject then
        local itemId = tonumber(tbl.itemObject.itemId)
        local info = ToolController:call("getToolInfoByIdForLua", itemId)
        if info then
            local item = luaToDict(tbl.itemObject)
            info:call("SetInfoFromServer", item)
        end
    end

    CCSafeNotificationCenter:postNotification("MSG.FLOWER.SUCCESS", params)
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("42600057"))

    return true
end

local MemberCmd = class("MemberCmd", LuaCommandBase)
function MemberCmd.create()
    local cmd = MemberCmd.new()
    cmd:initWithName("beautyGuard.getSendMemberView")
    cmd:send()
end

function MemberCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "MemberCmd:handleReceive")
    CCSafeNotificationCenter:postNotification("MSG.FLOWER.MEMBER", params)
    return true
end

local GetBeautyCmd = class("GetBeautyCmd", LuaCommandBase)
function GetBeautyCmd.create(uid)
    local cmd = GetBeautyCmd.new()
    cmd:initWithName("beautyGuard.getBeautyValue")
    cmd:putParam("uid", CCString:create(uid))
    cmd:send()
end

function GetBeautyCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "GetBeautyCmd:handleReceive")
    CCSafeNotificationCenter:postNotification("MSG.FLOWER.SUCCESS", params)
    return true
end

local SearchCmd = class("SearchCmd", LuaCommandBase)
function SearchCmd.create(nickName,serverId)
    local cmd = SearchCmd.new()
    cmd:initWithName("beautyGuard.searchUser")
    cmd:putParam("userName", CCString:create(nickName))
    if serverId then
        cmd:putParam("targetServerId", CCInteger:create(serverId))
    end
    cmd:send()
end

function SearchCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "SearchCmd:handleReceive")
    CCSafeNotificationCenter:postNotification("Player_Search_Result", params)
    return true
end

----command-----

function FlowerController.getInstance()
    if not _FlowerInstance then
        _FlowerInstance = FlowerController.new()
    end

    return _FlowerInstance
end

function FlowerController:ctor()
    --活动开启时间
    self.startTime = 0
    --送花结束时间
    self.sendEndTime = 0
    --送花多倍积分结束时间
    self.sendMultEndTime = 0
    --几倍积分
    self.multiple = 1
    --活动结束时间
    self.endTime = 0
    --top 3
    self.top3Arr = {}
    --佳人值
    self.beauty = 0
    --佳人排名
    self.rank = 0
    --骑士值
    self.knight = 0
    --骑士排名
    self.knightRank = 0
    --今日累积骑士值
    self.curKnight = 0
    --每日骑士值累计宝箱
    self.knightBoxes = {}

    registerScriptObserver(self, self.openValentine, "msg.valentine.send")
end

function FlowerController:initData(params)
    if not params then return end

  	local beautyGuard = params:objectForKey("beautyGuard")
    if beautyGuard then
        beautyGuard = dictToLuaTable(beautyGuard)
        -- dump(beautyGuard, "beautyGuard")

        if beautyGuard.msgId and beautyGuard.para and beautyGuard.special then
            local tbl = {}
            tbl.params = {}
            tbl.params.special = beautyGuard.special
            tbl.tip = getLang(beautyGuard.msgId, unpack(beautyGuard.para))
            require("game.flyHint.FlyHintManager").getManager():enQueue(luaToDict(tbl))
        end
    end
end

function FlowerController:parseData(data)
    if data.sendEndTime then
        self.sendEndTime = atoi(data.sendEndTime) / 1000
    end

    if data.sendMultEndTime then
        self.sendMultEndTime = atoi(data.sendMultEndTime) / 1000
    end

    if data.multiple then
        self.multiple = atoi(data.multiple)
    end

    if data.endTime then
        self.endTime = atoi(data.endTime) / 1000
    end

    self.top3Arr = {}
    if data.top3Array then
        self.top3Arr = data.top3Array
    end

    if data.beautyValue then
        self.beauty = atoi(data.beautyValue)
    end

    if data.selfRank then
        self.rank = atoi(data.selfRank)
    end

    if data.knightValue then
        self.knight = atoi(data.knightValue)
    end

    if data.knightRank then
        self.knightRank = atoi(data.knightRank)
    end

    if data.curKnight and data.box_information then
        self.curKnight = atoi(data.curKnight)
        self.knightBoxes = {}

        local count = #data.box_information
        local maxKnight = atoi(data.box_information[count].target_score)
        
        for i, v in ipairs(data.box_information) do
            table.insert(self.knightBoxes,
                {
                    reward = v.reward_id, 
                    state = v.has_got, 
                    target = v.target_score,
                    rewardIndex = v.target_id,
                    curPro = self.curKnight,
                    maxPro = maxKnight,
                })
        end

        for i = 1, count do --插入bottom数据
            self.knightBoxes[i].getRewardFunc = function()
                self:getReward(self.knightBoxes[i].rewardIndex)
            end
            if i == 1 then
                self.knightBoxes[1].bottom = "0"
            else
                self.knightBoxes[i].bottom = self.knightBoxes[i - 1].target
            end
        end
    end

    CCSafeNotificationCenter:postNotification("MSG.FLOWER.TOP")
end

function FlowerController:getMainData()
    MainDataCmd.create()
end

function FlowerController:getLocalData()
    LocalDataCmd.create()
end

function FlowerController:getReward(target_id)
    GetRewardCmd.create(target_id)
end

function FlowerController:search(nickName,serverId)
    SearchCmd.create(nickName,serverId)
end

function FlowerController:sendFlower(uid, itemId, count, useGold)
    local playerInfo = GlobalData:call("getPlayerInfo")
    local mineUid = playerInfo:getProperty("uid")
    if mineUid == uid then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("42600058"))
        return
    end

    local now = getTimeStamp()
    if now > self.sendEndTime then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("105801"))
        return
    end

    if useGold == nil then useGold = false end
    SendFlowerCmd.create(uid, itemId, count, useGold)
end 

function FlowerController:getMemberData()
    MemberCmd.create()
end

function FlowerController:getUserBeauty(uid)
    GetBeautyCmd.create(uid)
end

----主UI ICON----
function FlowerController:checkIcon()
    if isCrossServerNow() then return end
    if DynamicResourceController2:call("checkDynamicResource", "AllServerRank_face") == false then return end
    if CCCommonUtilsForLua:isFunOpenByKey("beauty_guard") == false then return end

    local actObj = ActivityController:call("getActObj", FlowerActivityId) 
    if actObj then
        local now = getWorldTime()
        local startTime = actObj:getProperty("startTime")
        local endTime = actObj:getProperty("endTime")
        if startTime < now and now < endTime then
            self:tryCreateIcon()
        end
    end
end

function FlowerController:getIconConfig()
	return { iconName = "game.flower.FlowerEntryIcon", iconType = 6, order = 2 }
end

function FlowerController:getSpeEndTime()
    return atoi(self.endTime)
end

function FlowerController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function FlowerController:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end
----主UI ICON----

function FlowerController:showPopView()
    if isCrossServerNow() then return end
    if DynamicResourceController2:call("checkDynamicResource", "AllServerRank_face") == false then return end
    if CCCommonUtilsForLua:isFunOpenByKey("beauty_guard") == false then return end
    
    local view = Drequire("game.flower.FlowerMainView"):create()
    PopupViewController:addPopupInView(view)
end

function FlowerController:openSendView(data)
    local u_info = data.u_info
    local uid = u_info.uid
    local name = u_info.name
    local beauty = data.score
    local pic = u_info.pic
    local picVer = u_info.picVer
    local picfraId = u_info.picfraId
    local view = Drequire("game.flower.FlowerSendView"):create(uid, name, beauty, pic, picVer, picfraId)
    PopupViewController:addPopupInView(view)
end

function FlowerController:showKnightTip()
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("42600059"))
end

function FlowerController:notifyHelp(data, country)
    local dialogId = "42600060"
    local param = {
        {
            type = 0,
            text = data[2],
        }
    }

    local detail = table.concat(data, ";")
    local chat = require("game.controller.ChatSharedController")
    chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE, dialogId, param, "FlowerNotifyHelp", detail)

    if country then
        chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_COUNTRY, dialogId, param, "FlowerNotifyHelpCountry", detail)
    end

    CCCommonUtilsForLua:call("flyHint", "", "", getLang("42600061"))
end

function FlowerController:touchShareMsg(param)
    if isCrossServerNow() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("610002"))
        return
    end

    -- local now = getTimeStamp()
    -- if now > self.sendEndTime then
    --     CCCommonUtilsForLua:call("flyHint", "", "", getLang("105801"))
    --     return
    -- end

    local data = splitString(param, ";")
    local uid = data[1]
    local name = data[2]
    local beauty = data[3]
    local pic = data[4]
    local picVer = data[5]
    local picfraId = data[6] or ""
    local view = Drequire("game.flower.FlowerSendView"):create(uid, name, beauty, pic, picVer, picfraId, false)
    PopupViewController:addPopupInView(view)
end

function FlowerController:openValentine(param)
    local data = dictToLuaTable(param)

    local view = Drequire("game.flower.FlowerSendView"):create(data.uid, data.name, 0, data.pic, data.picVer, data.picfraId)
    view:touchForbidden()
    PopupViewController:addPopupInView(view)
end

function FlowerController:purge()
    unregisterScriptObserver(self, "msg.valentine.send")
    _FlowerInstance = nil
end

return FlowerController
