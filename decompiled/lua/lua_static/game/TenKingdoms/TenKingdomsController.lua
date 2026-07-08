--十大王国 控制类
local TenKingdomsController = class("TenKingdomsController")

local TenKingdomsSendInfoCmd = class("TenKingdomsSendInfoCmd",LuaCommandBase)
function TenKingdomsSendInfoCmd.create(serverId,callBack)
	local ret = TenKingdomsSendInfoCmd.new()
	ret:initWithName("tenKingdoms.sendData")
    ret:putParam("serverId", CCInteger:create(serverId))
    ret.callBack = callBack
	ret:send() 
end

function TenKingdomsSendInfoCmd:handleReceive( dict )
     local tbl = self:parseMsg(dict)
    if self.callBack then
        self.callBack(tbl)
    end
   
    TenKingdomsController.getInstance():parseSendInfo(tbl)   
    return true
end

local _TenKingdomsInstance = nil

function TenKingdomsController.getInstance()
    if not _TenKingdomsInstance then
        _TenKingdomsInstance = TenKingdomsController.new()
    end

    return _TenKingdomsInstance
end

function TenKingdomsController:ctor()
   self.actId = "57592"
end


--主界面信息
function TenKingdomsController:reqData()
    utils.requestServer( 'tenKingdoms.data', 
            {}, nil, function ( tbl )
              
               self:parseData(tbl)
               
            end ,nil)

end
function TenKingdomsController:parseData(tbl)
   -- dump(tbl,"TenKingdomsController:parseData------",10)
    --送道具结束时间
    if tbl.sendEndTime then
        self.sendEndTime = atoi(tbl.sendEndTime) / 1000
    end
    --是否领取王国榜奖励 0未领取 1已领取
    if tbl.isRankReward then
        self.isRankReward  = tonumber(tbl.isRankReward)
    end
    --活动结束时间
    if tbl.endTime then
        self.endTime = atoi(tbl.endTime) / 1000
    end
    --前三名排行
    self.top3Arr = {}
    if tbl.top3Array then
        self.top3Arr = tbl.top3Array
    end
    ---我的积分
    if tbl.selfScore then
        self.selfScore = atoi(tbl.selfScore)
    end
    ---我的排名
    if tbl.selfRank then
        self.selfRank = atoi(tbl.selfRank)
    end

   --本服数据
    if tbl.myserver then
        self.myserver =  tbl.myserver
    end

    --积分进度
	self.scoreData = {}
	local function createScoreData(pro,awars,type)
		local value = {}
		value.pro = tonumber(pro)
		value.type = type
		value.award = {}
        for i,v in ipairs(awars) do
            local reward = {}
            reward.id = tonumber(v.id)
           
            reward.reward = v.rewardId
            reward.index = i
            reward.target = tonumber(v.score)
            reward.gained = v.hasGet == "2"
            
            table.insert(value.award,reward)
        end
        table.sort( value.award,function ( a,b )
            return a.index < b.index
         end)

        return value
    end
    --累计人气积分
    if tbl.serverScore and tbl.serverBoxInfo then
        self.scoreData[2] = createScoreData(tbl.serverScore,tbl.serverBoxInfo,1)
    end
    --个人贡献积分
    if tbl.playerBoxInfo and tbl.selfScore then
         self.scoreData[1] = createScoreData(tbl.selfScore,tbl.playerBoxInfo,0)
    end

    CCSafeNotificationCenter:postNotification("TenKingdoms_refresh")
end
--领取宝箱奖励
--type(int) 领奖类型 0个人贡献宝箱  1本服人气宝箱  2王国榜领奖
--index(int) 如果是领宝箱奖励就传宝箱id  如果是王国榜奖励就不穿了
function TenKingdomsController:reqBoxReward(type,index)
    
    local indexObj = index and {"index",CCInteger:create(index)} or nil
    utils.requestServer( 'tenKingdoms.reward', 
            {{"type",CCInteger:create(type)},indexObj}, nil, function ( tbl )
                --dump(tbl,"TenKingdomsController:reqBoxReward------")
                if type < 2 then
                    self.scoreData[type + 1].award[index].gained = true
                else
                    self.isRankReward = 1
                end
               
                if tbl.rewardArray and #tbl.rewardArray >0 then
                    createTableFlyReward(tbl.rewardArray )
                end
                CCSafeNotificationCenter:postNotification("TenKingdoms_refresh")
            end ,nil)

end
--赠送道具界面
function TenKingdomsController:reqSendInfo(serverId,callBack)
    TenKingdomsSendInfoCmd.create(serverId,callBack)
end
function TenKingdomsController:parseSendInfo(tbl)
    --dump(tbl,"TenKingdomsController:parseSendInfo------",10)
    if type(tbl) == "boolean" then
       tbl = {}
    end
    self.serverInfo = {}
    if tbl.serverInfo then
        self.serverInfo = tbl.serverInfo
    end
    self.rankArray = {}
    if tbl.rankArray then
        self.rankArray = tbl.rankArray
    end
    if not table.isNilOrEmpty(self.serverInfo) then 
        local view = Drequire("game.TenKingdoms.TenKingdomsSendView"):create()
        PopupViewController:addPopupInView(view)
    else
        ---提示没找到相应王国
        LuaController:flyHint("","",getLang("52095541"))
    end
   
   -- CCSafeNotificationCenter:postNotification("TenKingdomsSendView_refresh")
end
--赠送道具
--服务器id  道具id  数量  是否使用金币
function TenKingdomsController:reqSend(serverId,itemId,count,isUseGold)
    utils.requestServer( 'tenKingdoms.send', 
            {{"serverId",CCInteger:create(serverId)},{"itemId",CCString:create(itemId)},
            {"count",CCInteger:create(count)},{"goldBuyItem",CCBool:create(isUseGold)}}, nil, function ( tbl )
                --dump(tbl,"TenKingdomsController:reqSend------")
                if tbl.score then
                    self.serverInfo.score = tonumber(tbl.score)
                end
                if tbl.selfScore then
                    self.selfScore = tonumber(tbl.selfScore)
                end
                local info = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
                 --扣道具 or 金币
                 if isUseGold then
                    local price = info and info:getProperty("price") or 0
                    local gold = math.max(GlobalData:call("getPlayerInfo"):getProperty("gold") - price*count,0) 
                    GlobalData:call("getPlayerInfo"):setProperty("gold", gold)
                    CCSafeNotificationCenter:call("postNotification", "city_resources_update")
                else
                   if info then
                        local num = math.max(info:call("getCNT") - count,0)
                        info:call("setCNT",num)
                    end
                end

                  CCSafeNotificationCenter:postNotification("TenKingdomsSendView_refresh")
               
            end ,nil)

end

----主UI ICON----
function TenKingdomsController:checkIcon()
   
    if isCrossServerNow() then return end
    --if DynamicResourceController2:call("checkDynamicResource", "TenKingdoms_face") == false then return end
    if CCCommonUtilsForLua:isFunOpenByKey("ten_kingdoms") == false then return end

    local actObj = ActivityController:call("getActObj", self.actId) 
    if actObj then
        local now = getWorldTime()
        local startTime = actObj:getProperty("startTime")
        local endTime = actObj:getProperty("endTime")
        if startTime < now and now < endTime then
            self:tryCreateIcon()
        end
    end
end

function TenKingdomsController:getIconConfig()
   return { iconName = "game.TenKingdoms.TenKingdomsIcon", iconType = 1, order = 1.5 }
  
end

function TenKingdomsController:getSpeEndTime()
    return atoi(self.endTime)
end

function TenKingdomsController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function TenKingdomsController:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end
----主UI ICON----

function TenKingdomsController:showPopView()
    if isCrossServerNow() then return end
    --if DynamicResourceController2:call("checkDynamicResource", "TenKingdoms_face") == false then return end
    if CCCommonUtilsForLua:isFunOpenByKey("ten_kingdoms") == false then return end
    
    local view = Drequire("game.TenKingdoms.TenKingdomsMainView"):create()
    PopupViewController:addPopupInView(view)
end

function TenKingdomsController:openSendView(id,callBack)
       self:reqSendInfo(id,callBack)
end

function TenKingdomsController:showKnightTip()
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("42600059"))
end


function TenKingdomsController:purge()
    _FlowerInstance = nil
end

return TenKingdomsController
