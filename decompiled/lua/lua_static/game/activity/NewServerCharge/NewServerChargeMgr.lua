local NewServerChargeMgr = class("NewServerChargeMgr")

local s_instance = nil

function NewServerChargeMgr.getInstance()
    if not s_instance then
        s_instance = NewServerChargeMgr.new()
    end

    return s_instance
end

function NewServerChargeMgr:ctor()
    self.maxNum = 0
    self.curNum = 0
    self.freeBoxes = {}
    self.allBuyGift = {}
    self.rewardList = {}
end

function NewServerChargeMgr:showPopupView()
    local view = Drequire("game.activity.NewServerCharge.NewServerChargeView").new()
    PopupViewController:addPopupInView(view)
end

function NewServerChargeMgr:parseData(data)
    self.curNum = atoi(data.sumNum)
    
    local count = table.getn(data.allFreeInfo or {})
    if count > 0 then
        self.maxNum = atoi(data.allFreeInfo[count].num)
    end

    self.freeBoxes = {}
    for i, v in ipairs(data.allFreeInfo) do
        table.insert(self.freeBoxes,
            {
                reward = v.rewardId, 
                state = v.hasGet, 
                target = v.num,
                rewardIndex = v.id,
                curPro = self.curNum,
                maxPro = self.maxNum,
            })
    end

    for i = 1, count do --插入bottom数据
        self.freeBoxes[i].getRewardFunc = function()
            self:receiveRwd(self.freeBoxes[i].rewardIndex)
        end
        if i == 1 then
            self.freeBoxes[1].bottom = "0"
        else
            self.freeBoxes[i].bottom = self.freeBoxes[i - 1].target
        end
    end

    self.allBuyGift = data.allBuyGift or {}
    for _, data in ipairs(self.allBuyGift) do
        table.insert(self.rewardList, data.reward)
    end

    if #self.rewardList > 0 then
        GlobalData:call("requestMultiRewardData", self.rewardList)
    end

    CCSafeNotificationCenter:postNotification("NewServerChargeView:refreshView")
end

function NewServerChargeMgr:getFreeBoxes()
    return self.freeBoxes
end

function NewServerChargeMgr:getAllBuyGift()
    return self.allBuyGift
end

function NewServerChargeMgr:lazyInitConfig()
    self.configData = {}

    local xmlData = CCCommonUtilsForLua:getGroupByKey("new_server_recharge_number")
    for _, data in pairs(xmlData) do
        self.configData[data.exchange_id] = data
    end
end

function NewServerChargeMgr:getGiftConfig(giftId)
    if not self.configData then
        self:lazyInitConfig()
    end

    return self.configData[giftId] or {}
end

function NewServerChargeMgr:reqData()
    utils.requestServer("newserver.data",  
    nil, nil,function ( tbl )
        -- dump(tbl, "newserver.data")
        self:parseData(tbl)        
    end)
end

function NewServerChargeMgr:receiveRwd(id)
    utils.requestServer("newserver.free.reward",  
    {{"id", CCString:create(id)}},
         nil,function ( tbl )
            -- dump(tbl, "newserver.free.reward")
        if tbl.rewardArray then
            local allRewards = {}
            for k, v in pairs(tbl.rewardArray) do
                table.insert(allRewards, v)
            end
            createTableFlyReward(allRewards, false)
        end

        if tbl.sumNum then

        end
    end)
end

return NewServerChargeMgr