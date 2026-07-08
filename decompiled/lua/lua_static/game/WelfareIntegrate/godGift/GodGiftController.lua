local GodGiftController = class("GodGiftController")

local _GodGiftInstance = nil

---------------------cmd start---------------------

----主页面数据----
local GodGiftDataCmd = class("GodGiftDataCmd", LuaCommandBase)
function GodGiftDataCmd:create()
    local ret = GodGiftDataCmd.new()
    ret:initWithName("godGift.info")
	return ret
end

function GodGiftDataCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "GodGiftDataCmd handleReceive")
    GodGiftController.getInstance():parseData(tbl)
    return true
end

----选择道具----
local GodGiftChooseCmd = class("GodGiftChooseCmd", LuaCommandBase)
function GodGiftChooseCmd:create(itemId)
    local ret = GodGiftChooseCmd.new()
    ret:initWithName("godGift.choose")
    ret:putParam("item", CCString:create(tostring(itemId)))
	return ret
end

function GodGiftChooseCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "GodGiftChooseCmd handleReceive")
    GodGiftController.getInstance():parseData(tbl)
    return true
end

----签到----
local GodGiftSignCmd = class("GodGiftSignCmd", LuaCommandBase)
function GodGiftSignCmd:create(itemId)
    local ret = GodGiftSignCmd.new()
    ret:initWithName("godGift.sign")
	return ret
end

function GodGiftSignCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "GodGiftSignCmd handleReceive")
    GodGiftController.getInstance():parseData(tbl)
    return true
end

----祝福----
local GodGiftWishCmd = class("GodGiftWishCmd", LuaCommandBase)
function GodGiftWishCmd:create()
    local ret = GodGiftWishCmd.new()
    ret:initWithName("godGift.wish")
	return ret
end

function GodGiftWishCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "GodGiftWishCmd handleReceive")
    tbl.playRandom = 1
    GodGiftController.getInstance():parseData(tbl)
    return true
end 

----领奖----
local GodGiftAwardCmd = class("GodGiftAwardCmd", LuaCommandBase)
function GodGiftAwardCmd:create()
    local ret = GodGiftAwardCmd.new()
    ret:initWithName("godGift.award")
	return ret
end

function GodGiftAwardCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "GodGiftAwardCmd handleReceive")
    GodGiftController.getInstance():parseData(tbl)
    return true
end 

----其他玩家数据----
local GodGiftOtherDataCmd = class("GodGiftOtherDataCmd", LuaCommandBase)
function GodGiftOtherDataCmd:create(uid)
    local ret = GodGiftOtherDataCmd.new()
    ret:initWithName("godGift.getInfo")
    ret:putParam("uid", CCString:create(tostring(uid)))
	return ret
end

function GodGiftOtherDataCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "GodGiftOtherDataCmd handleReceive")
    CCSafeNotificationCenter:postNotification("GodGiftHelpView:updateView", params)
    return true
end

----助力----
local GodGiftHelpCmd = class("GodGiftHelpCmd", LuaCommandBase)
function GodGiftHelpCmd:create(uid)
    local ret = GodGiftHelpCmd.new()
    ret:initWithName("godGift.help")
    ret:putParam("uid", CCString:create(tostring(uid)))
	return ret
end

function GodGiftHelpCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "GodGiftHelpCmd handleReceive")
    CCSafeNotificationCenter:postNotification("GodGiftHelpView:updateView", params)
    return true
end

----记录----
local GodGiftRecordCmd = class("GodGiftRecordCmd", LuaCommandBase)
function GodGiftRecordCmd:create()
    local ret = GodGiftRecordCmd.new()
    ret:initWithName("godGift.getHistory")
	return ret
end

function GodGiftRecordCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "GodGiftRecordCmd handleReceive")
    CCSafeNotificationCenter:postNotification("GodGiftLuckyGuyView:updateView", params)
    return true
end

----check是否能能购买

local GodGiftCheckPayCmd = class("GodGiftCheckPayCmd", LuaCommandBase)
function GodGiftCheckPayCmd.create(cmdName,callback)
    local ret = GodGiftCheckPayCmd.new()
    
    ret:initWithName(cmdName)
     ret.callback = callback
      ret:send()
    
end

function GodGiftCheckPayCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    
    if  self.callback then
         self.callback(tbl)
    end
    if type(tbl) == "boolean" then return tbl end
    
  
    return true
end


------补签协议
local GodGiftAddsignCmd = class("GodGiftAddsignCmd", LuaCommandBase)
function GodGiftAddsignCmd.create()
    local ret = GodGiftAddsignCmd.new()
    
    ret:initWithName("godGift.addSign")
    
    ret:send()
    
end

function GodGiftAddsignCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
   
    if type(tbl) == "boolean" then return tbl end
    
     GodGiftController.getInstance():parseAddsign(tbl)
  
    return true
end



---------------------cmd finish--------------------- 
--页面状态
local StateType = 
{
    Idle = 0,
    Choose = 1,
    Sign = 2,
    Pray = 3,
    Reward = 4,
    RewardGet = 5,
}

function GodGiftController.getInstance()
    if not _GodGiftInstance then
        _GodGiftInstance = GodGiftController.new()
    end

    return _GodGiftInstance
end

function GodGiftController:ctor()
    self.isShow = false
    self.state = 0
    self.finishTime = 0
    self.items = {}
    self.itemId = -1
    self.itemNum = 0
    self.help = 0
    self.helpMax = 0
    self.canWish = 0
    self.wishMax = 0
    self.isSign = false
    self.aniPos = -1
    self.history = {}
    self.playRandom = 0
    self.doublePrice = "" 
    self.signPrice = 0
    self.addSignTimes = 0
    self.canTwice = true
    self.canAddSign = false
    self.openDay = 1
end

function GodGiftController:initData(dict)
    if not dict then return end
	local params = dict:objectForKey("godGift")
    if params then
        local tbl = dictToLuaTable(params)
        -- dump(tbl, "GodGiftController:initData")
        if tbl.isShow then
            self.isShow = (tbl.isShow == "1")
        end
	end
end

function GodGiftController:getItemsData(items)
    local data = {}
    for k, v in pairs(items) do
      local item =  self:getConfigData(v) 

      if item and item.isHide and   item.isHide == "1" then 
        Dprint("")
      else 
        data[#data + 1] = v
      end 
    end 
    return  data
end 

function GodGiftController:parseData(data)
    dump(data,"GodGiftController---")
    local notifyViewChange = false
    if data.state then 
        self.state = atoi(data.state) 
        notifyViewChange = true
    end

    self.aniPos = -1
    self.playRandom = data.playRandom or 0

    if data.finishTime then self.finishTime = atoi(data.finishTime) / 1000 end
    if data.items then self.items = self:getItemsData(data.items)end
    if data.item then self.itemId = atoi(data.item) end
    if data.num then self.itemNum = atoi(data.num) end
    if data.help then self.help = atoi(data.help) end
    if data.helpMax then self.helpMax = atoi(data.helpMax) end
    if data.canWish then self.canWish = atoi(data.canWish) end
    if data.wishMax then self.wishMax = atoi(data.wishMax) end
    if data.isSign then self.isSign = (data.isSign == "1") end
    if data.history then self.history = data.history end
    if data.pos then self.aniPos = atoi(data.pos) + 1 end
    if data.tip then LuaController:flyHint("", "", getLang(data.tip)) end
    if data.reward then createTableFlyReward(data.reward, false) end

   
     
    

    --价格
    local GoldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
   
   

    local goldItem = GoldExchangeList["764491"]             
    self.doublePrice = goldItem ~= nil and LuaController:call("getDollarString", goldItem.dollar, goldItem.product_id) or ""    
   
    goldItem = GoldExchangeList["764492"]
    self.signPrice = goldItem ~= nil and LuaController:call("getDollarString", goldItem.dollar, goldItem.product_id) or ""  
    
    
    if data.addSign then
        self.addSignTimes = tonumber(data.addSign)
    end
    if data.canTwice then
        self.canTwice = data.canTwice == "1"
    end
    if data.canAddSign  then
        self.canAddSign = data.canAddSign == "1"
    end

    if data.openday then
        self.openDay = tonumber(data.openday)
    end
    ---配置的宝箱rewardid
    if data.signReward then
       self.boxRewardId = data.signReward 
    end
    ---领奖的签到次数
    if data.signCount then
       self.signTimes =  tonumber(data.signCount)
    end
    --配置的领奖消耗次数
    if data.rewardCount then
        self.delTimes =  tonumber(data.rewardCount)
    end
    CCSafeNotificationCenter:postNotification("GodGift.StateChange")
    CCSafeNotificationCenter:postNotification("GodGift.DataChange")
    
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateGodGift"), "1")
    CCSafeNotificationCenter:postNotification(MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:postNotification(MSG_UPDATE_TIP_COUNT_MAIN)
end

function GodGiftController:getInviteConfig()
    if not self.inviteConfig then
        self.inviteConfig = {}
        
        local xmlData = CCCommonUtilsForLua:getGroupByKey("god_blessing_invite")
        for _, data in pairs(xmlData or {}) do
            if data.num then
                self.inviteConfig[data.num] = data
            end
        end
    end

    return self.inviteConfig
end

function GodGiftController:getColorConfig()
    if not self.colorConfig then
        self.colorConfig = {}
        local colorK1 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "god_blessing", "k1")
        local solts = splitString(colorK1, "|") or {}
        for _, solt in ipairs(solts) do
            local cc = splitString(solt, ";")
            if #cc == 2 then
                local limit = splitString(cc[1], "-")
                local color = atoi(cc[2])
                self.colorConfig[color] = limit
            end
        end
    end
    return self.colorConfig
end

function GodGiftController:getColorByNum(num)
    local colorConfig = self:getColorConfig()
    local color = 1
    for index, limit in ipairs(colorConfig) do
        local low = atoi(limit[1])
        local up = atoi(limit[2])
        if low <= atoi(num) and atoi(num) <= up then
            color = index
            break
        end
    end

    return getRGBByQuality(color)
end

function GodGiftController:getInviteExtern(helpNum)
    local inviteConfig = self:getInviteConfig()
    if inviteConfig[tostring(helpNum)] then
        return atoi(inviteConfig[tostring(helpNum)].value)
    end

    return 0
end

--邀请帮助
function GodGiftController:sencCommonMessage()
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo:call("isInAlliance") == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("108105"))
        return
    end

    local mineUid = playerInfo:getProperty("uid")
    local myAllianceId = playerInfo:call("getAllianceId")
    
    local param = 
    {
        key = "GodGiftHelp",
        uid = mineUid,
        finishTime = self.finishTime,
    }
    --回调参数
    local json = require("CommonLib.dkjson")
    local paramStr = json.encode(param)

    local content = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "god_blessing", "k2")
    local textColor = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "god_blessing", "k3")
    local clickedTextColor = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "god_blessing", "k4")
    local bubbleImageName = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "god_blessing", "k5")
    local clickedBubbleImageName = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "god_blessing", "k6")

    local tData = {
        channelType = 1,
        channelId = myAllianceId,
        content = content,
        post = 39,
        extra = 
        {
            sourceType = 1,
            isShowHorn = 0,
            isSelfCanClick = 1,
            recordClickStatu = 1,
            bubbleImageName = bubbleImageName,
            clickedBubbleImageName = clickedBubbleImageName,
            
            contentInfo = 
            {
                contentType = 2,
                textColor = textColor,
                clickedTextColor = clickedTextColor,
                clickInfo =
                {
                    jumpType = 1,
                    param = paramStr,
                },
                replaceWords = 
                {
                    {
                        content = tostring(self.help),
                        contentType = 1,
                    },
                    {
                        content = tostring(self.helpMax),
                        contentType = 1,
                    }
                }
            }
        }
    }

    require("game.controller.ChatSharedController").onSharedChatDialogV2019(tData)
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("681118"))
end

--聊天点击回调
function GodGiftController:handleClickMessage(pData)
    if isCrossServerNow() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("610002"))
        return
    end
    --分享的已结束
    local now = GlobalData:call("getTimeStamp")
    if now > atoi(pData.finishTime) then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("681296"))
        return
    end

    local view = Drequire("game.WelfareIntegrate.godGift.GodGiftHelpView"):create(pData.uid)
    PopupViewController:addPopupView(view)
end

function GodGiftController:isChooseState()
    return self.state == StateType.Choose
end

function GodGiftController:isSignState()
    return self.state == StateType.Sign
end

function GodGiftController:isPrayState()
    return self.state == StateType.Pray
end

function GodGiftController:isRewardState()
    return self.state == StateType.Reward
end

function GodGiftController:isRewardGetState()
    return self.state == StateType.RewardGet
end

function GodGiftController:getContinueDays()
    return self.itemNum > 0 and string.len(tostring(self.itemNum)) or 0
end

function GodGiftController:getAllNumTable()
    local result = {}
    if self.itemNum > 0 then
        local numStr = tostring(self.itemNum)
        local len = string.len(numStr)
        
        for i = len, 1, -1 do
            table.insert(result, string.sub(numStr, i, i))
        end
    end
    return result
end

function GodGiftController:reqData()
    local cmd = GodGiftDataCmd:create()
    cmd:send()
end

function GodGiftController:chooseItem(itemId)
    local cmd = GodGiftChooseCmd:create(itemId)
    cmd:send()
end

function GodGiftController:signToday()
    local cmd = GodGiftSignCmd:create()
    cmd:send()
end

function GodGiftController:wish()
    local cmd = GodGiftWishCmd:create()
    cmd:send()
end

function GodGiftController:getAward()
    local cmd = GodGiftAwardCmd:create()
    cmd:send()
end

function GodGiftController:getOtherData(uid)
    local cmd = GodGiftOtherDataCmd:create(uid)
    cmd:send()
end

function GodGiftController:helpOther(uid)
    local cmd = GodGiftHelpCmd:create(uid)
    cmd:send()
end

function GodGiftController:getRecord()
    local cmd = GodGiftRecordCmd:create()
    cmd:send()
end

function GodGiftController:reqCheckPayCmd( cmd, callback )
    -- body   
    GodGiftCheckPayCmd.create(cmd,callback)
end

function GodGiftController:reqAddsign()
    GodGiftAddsignCmd.create()
end

function GodGiftController:parseAddsign( tbl )
    -- body
    self.addSignTimes =  self.addSignTimes - 1
    self:parseData(tbl)
end

--累计宝箱领奖
function GodGiftController:reqGetBoxReward()
    utils.requestServer( 'godGift.getSignReward', 
          {}, nil, function ( tbl )
          if tbl.reward then
                createTableFlyReward(tbl.reward)
          end
          self.signTimes =  tonumber(tbl.signCount)
          CCSafeNotificationCenter:postNotification("GodGift.StateChange")
      end )
end

function GodGiftController:getConfigData(itemId)  
    if not self.configMap then
        self.configMap = {}
        local xmlData = CCCommonUtilsForLua:getGroupByKey("god_blessing_goods")
        for _, data in pairs(xmlData) do
            self.configMap[data.goods] = data
        end
    end

    return self.configMap[tostring(itemId)] or {["order"] = 66, ["color"] = 1}
end

function GodGiftController:purge()
    _GodGiftInstance = nil
end

return GodGiftController