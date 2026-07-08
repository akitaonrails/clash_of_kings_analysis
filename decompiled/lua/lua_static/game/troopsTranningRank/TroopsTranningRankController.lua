--厉兵秣马活动 控制类
local TroopsTranningRankController = class("TroopsTranningRankController")

local _TroopsTranningRankInstance = nil

function TroopsTranningRankController.getInstance()
    if not _TroopsTranningRankInstance then
        _TroopsTranningRankInstance = TroopsTranningRankController.new()
    end

    return _TroopsTranningRankInstance
end

function TroopsTranningRankController:ctor()
   self.actId = "57614"

end
--主界面信息
function TroopsTranningRankController:reqData()
    utils.requestServer( 'ready_for_battle.data', 
            {}, nil, function ( tbl )
              
               self:parseData(tbl)
               
            end ,nil)

end
function TroopsTranningRankController:parseData(tbl)
   -- dump(tbl,"TroopsTranningRankController:parseData------",10)
    --前三名排行
    self.top3Arr = {}
    if tbl.kingdomTop3Array then
        self.top3Arr = tbl.kingdomTop3Array
    end
    ---我的总积分
    if tbl.totalScore then
        self.totalScore = tbl.totalScore
    end
    ---我的排名
    if tbl.selfRank then
        self.selfRank = tonumber(tbl.selfRank)
    end
    --训练士兵积分
    if tbl.soldierScore then
        self.soldierScore = tbl.soldierScore
    end
    --兵种进阶积分
    if tbl.soldierStrenScore then
        self.soldierStrenScore = tbl.soldierStrenScore
    end
    --技能强化积分
    if tbl.skillStrengthenScore then
        self.skillStrengthenScore = tbl.skillStrengthenScore
    end
    --捐献积分
    if tbl.donateScore then
        self.donateScore = tbl.donateScore
    end
    --我的王国排行
    if tbl.kingdomSelfRank then
        self.kingdomSelfRank = tonumber(tbl.kingdomSelfRank)
    end
    --王国总分
    if tbl.kingdomSelfScore then
        self.kingdomSelfScore = tbl.kingdomSelfScore
    end
    --加积分结束时间
    if tbl.addScoreEndTime then
        self.addScoreEndTime = tonumber(tbl.addScoreEndTime)/1000
    end
    --捐赠物资配置 道具id;积分|道具id;积分
    if tbl.donateItemConfig and tbl.donateItemConfig ~= "" then
        self.donateItemConfig = {}
        local config = string.splitNSep(tbl.donateItemConfig,"|;")
        for i,v in ipairs(config) do
            if not self.donateItemConfig[v[1]] then
                self.donateItemConfig[v[1]] = tonumber(v[2])
            end
        end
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
            reward.reward = v.reward
            reward.index = tonumber(v.index)
            reward.target = tonumber(v.score)
            reward.gained = v.isReceived == "1"
            
            table.insert(value.award,reward)
        end
        table.sort( value.award,function ( a,b )
            return a.index < b.index
         end)

        return value
    end
    --个人积分进度宝箱
    if tbl.totalScore and tbl.userBoxInfo then
        self.scoreData[1] = createScoreData(tbl.totalScore,tbl.userBoxInfo,1)
    end
    --王国积分进度宝箱
    if tbl.kingdomSelfScore and tbl.kingdomBoxInfo then
         self.scoreData[2] = createScoreData(tbl.kingdomSelfScore,tbl.kingdomBoxInfo,2)
    end

    --领奖开始时间
    if tbl.sendRewardStartTime then
        self.sendRewardStartTime = tonumber(tbl.sendRewardStartTime)/1000
    end
    --领奖最低分
    if tbl.sendRewardMinScore then
        self.sendRewardMinScore = tonumber(tbl.sendRewardMinScore)
    end
    --是否领过王国榜奖励
    if tbl.getServerRankReward then
        self.getServerRankReward = tbl.getServerRankReward == "1"
    end
    --金币积分总积分
    if tbl.donateGoldScore then
        self.donateGoldScore = tonumber(tbl.donateGoldScore)
    end
    --捐献1个金币给的分
    if tbl.goldScoreConfig then
        self.goldScoreConfig = tonumber(tbl.goldScoreConfig)
    end
    
    CCSafeNotificationCenter:postNotification("TroopsTranning_refresh")
end
--领取宝箱奖励
--type(int) 领奖类型 0个人贡献宝箱  1本服人气宝箱  2王国榜领奖
--index(int) 如果是领宝箱奖励就传宝箱id  如果是王国榜奖励就不穿了
function TroopsTranningRankController:reqBoxReward(type,index)
    local protoName = {"ready_for_battle.ownBoxReceive","ready_for_battle.kingdomBoxReceive"}
   
    utils.requestServer( protoName[type], 
            {{"index",CCInteger:create(index)}}, nil, function ( tbl )
                --dump(tbl,"TroopsTranningRankController:reqBoxReward------")
                if  self.scoreData[type] and self.scoreData[type].award[index] then
                    self.scoreData[type].award[index].gained = true
                end
               if  not table.isNilOrEmpty(tbl.rewardArray) then
                    createTableFlyReward(tbl.rewardArray)
                end
                CCSafeNotificationCenter:postNotification("TroopsTranning_refresh")
            end ,nil)

end


--捐献道具
--donateItem|String|回收的道具和数量 道具id;数量|道具id;数量
function TroopsTranningRankController:reqDonate(donateItem)
    utils.requestServer( 'ready_for_battle.donate', 
            {{"donateItem",CCString:create(donateItem)}}, nil, function ( tbl )
                --dump(tbl,"TroopsTranningRankController:reqSend------")
                if tbl.donateTotalScore then
                    self.donateScore = tonumber(tbl.donateTotalScore)
                end
                --提示捐献成功
                LuaController:flyHint("", "", getLang("164116")) 
               CCSafeNotificationCenter:postNotification("TroopsTranning_refresh")
            end ,nil)

end
--金币捐献
function TroopsTranningRankController:reqDonateGold(gold)
    utils.requestServer( 'ready_for_battle.donateGold', 
            {{"goldNum",CCInteger:create(gold)}}, nil, function ( tbl )
                --dump(tbl,"TroopsTranningRankController:reqDonateGold------")
                if tbl.donateGoldTotalScore then
                    self.donateGoldScore = tonumber(tbl.donateGoldTotalScore)
                end
                --提示捐献成功
                LuaController:flyHint("", "", getLang("164116")) 
               CCSafeNotificationCenter:postNotification("TroopsTranning_refresh")
            end ,nil)

end
--领主榜领奖
function TroopsTranningRankController:reqGetRankReward(callBack)
    utils.requestServer( 'ready_for_battle.getKingdomRankReward', 
            {}, nil, function ( tbl )
              self.getServerRankReward = true
              if  not table.isNilOrEmpty(tbl.rewardArray) then
                createTableFlyReward(tbl.rewardArray)
              end
              if callBack then
                callBack()
              end
            end ,nil)

end
--领主榜是否能领奖
function TroopsTranningRankController:isCanGetReward()
    --活动没结束 && 当前时间大于领奖开始时间 && 没领过奖 && 总积分 > 最低积分 && 排名前10
    local isReward =  getWorldTime() < self.endTime and getTimeStamp() > self.sendRewardStartTime and not self.getServerRankReward and tonumber(self.totalScore )>= self.sendRewardMinScore and self.kingdomSelfRank > 0 and self.kingdomSelfRank<=10
    return isReward
end

----主UI ICON----
function TroopsTranningRankController:checkIcon()
   
    if isCrossServerNow() then return end
    if CCCommonUtilsForLua:isFunOpenByKey("ready_for_battle") == false then return end
    local actObj = ActivityController:call("getActObj", self.actId) 
    if actObj then
        local now = getWorldTime()
        local startTime = actObj:getProperty("startTime")
        local endTime = actObj:getProperty("endTime")
        self.endTime = endTime
        if startTime < now and now < endTime then
            self:tryCreateIcon()
        end
    end
end

function TroopsTranningRankController:getIconConfig()
   return { iconName = "game.troopsTranningRank.TroopsTranningIcon", iconType = 1, order = 1.5 }
  
end

function TroopsTranningRankController:getSpeEndTime()
    return atoi(self.endTime)
end

function TroopsTranningRankController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function TroopsTranningRankController:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end
----主UI ICON----

function TroopsTranningRankController:showPopView()
    if isCrossServerNow() then return end
    if CCCommonUtilsForLua:isFunOpenByKey("ready_for_battle") == false then 
        LuaController:flyHint("","",getLang("E100091"))  --E100091=领主大人，资源下载中，请稍后尝试操作。
        return
     end
    local view = Drequire("game.troopsTranningRank.TroopsTranningMainView"):create()
    PopupViewController:addPopupInView(view)
end
function TroopsTranningRankController:purge()
    _TroopsTranningRankInstance = nil
end

return TroopsTranningRankController
