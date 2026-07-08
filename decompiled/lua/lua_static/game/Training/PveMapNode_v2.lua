---
--- Created by pengzhou.
--- DateTime: 2018/5/8 下午5:15
---

--- 宝箱状态
local BaoXiangType = {
    normal = 1, -- 普通宝箱
    normal_open = 2, -- 普通宝箱 打开
    normal_lock = 3,

    da = 4,  -- 大宝箱
    da_open = 5, -- 大宝箱 打开
    da_lock = 6,

    type_end = 7,
}


local BaoXiangConfig = {
    [BaoXiangType.normal]       = {icon = "common11baoxianghui.png",},
    [BaoXiangType.normal_open]  = {icon = "common11baoxiangkaihui.png",},
    [BaoXiangType.normal_lock]  = {icon = "common11baoxianghui.png",},

    [BaoXiangType.da]           = {icon = "common11baoxiangjin.png",},
    [BaoXiangType.da_open]      = {icon = "common11baoxiangkaijin.png",},
    [BaoXiangType.da_lock]      = {icon = "common11baoxiangjin.png",},
}


-- 城堡状态
local CityType = {
    unlock = 1,         -- 已占领
    attack = 2,         -- 进行中
    lock = 3,           -- 未解锁

}

Drequire("game.CommonPopup.HeroPveRewardShowView")

local PveController = require("game.Training.PveController")
local PveDataController = require("game.Training.PveDataController")

local PveMapNode_v2 = class("PveMapNode_v2",
function()
    return cc.Node:create()
end)

function PveMapNode_v2:create(index)
    local view = PveMapNode_v2.new()
    Drequire("game.Training.PveMapNode_v2_ui"):create(view, 0)
    if view:initView(index) == false then
        return nil
    end
    return view
end

function PveMapNode_v2:initView(index)

    local idx = tonumber(index)
    self.idx = idx

    self:initNodeEvent()
    self:updateView()

    return true
end

function PveMapNode_v2:isCity()
    return self.idx % 2 == 1
end


function PveMapNode_v2:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end

function PveMapNode_v2:updateView(ref)

    --Dprint("@@ PveMapNode_v2:updateView", self:getLevel(), self:getCurStage())

    local stage = self:getCurStage() --- 当前进行关卡
    local PveDataController = require("game.Training.PveDataController")
    local receiveStages = PveDataController.getInstance().receiveStages

    local PveDataController = require("game.Training.PveDataController")
    if PveDataController.getInstance():isInEndlessView() then
        local addExt = self.idx % 30
        if addExt == 0 then
            addExt = 30
        end
        self.idx = math.floor((stage - 1) / 15) * 30 + addExt
    end

    local list = string.split(receiveStages, ';')
    local level = self:getLevel()

    if self:isCity() then
        -- 城堡
        self.ui.m_cityNode:setVisible(true)
        self.ui.m_boxMainNode:setVisible(false)

        if level < stage then
            self:initCityState(CityType.unlock)
        elseif level == stage then
            self:initCityState(CityType.attack)
        else
            self:initCityState(CityType.lock)
        end

    else
        -- 宝箱
        self.ui.m_cityNode:setVisible(false)
        self.ui.m_boxMainNode:setVisible(true)

        local isHave = false

        if PveDataController.getInstance():isInEndlessView() then
            isHave = level <= atoi(receiveStages)
        else
            for i, v in ipairs(list) do
                if tonumber(v) == level then
                    isHave = true
                    break
                end
            end
        end

        if self.idx % 10 == 0 then -- 大宝箱
            if isHave then
                self:initBaoXiang(BaoXiangType.da_open)
            elseif level < stage then
                self:initBaoXiang(BaoXiangType.da)
            else
                self:initBaoXiang(BaoXiangType.da_lock)
            end

        else

            if isHave then
                self:initBaoXiang(BaoXiangType.normal_open)
            elseif level < stage then
                self:initBaoXiang(BaoXiangType.normal)              
            else
                self:initBaoXiang(BaoXiangType.normal_lock)
            end
        end
    end
end


function PveMapNode_v2:onEnter()

    --Dprint("@@ PveMapNode_v2:onEnter", self:getLevel())
    if self:isCity() then
        registerScriptObserver(self, self.addAttackAni, "MsgShowOremoveEffect")
    end

    registerScriptObserver(self, self.updateView, "PveMapNode_v2_updateView")
    registerScriptObserver(self, self.refreshRewardList, MSG_GET_REWARD_DETAIL_BACK)

end

function PveMapNode_v2:onExit()
    if self:isCity() then
        unregisterScriptObserver(self, "MsgShowOremoveEffect")
    end
    unregisterScriptObserver(self, "PveMapNode_v2_updateView")
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function PveMapNode_v2:refreshRewardList()

    if self.m_needOpenRewardView  then
        local rwd = GlobalData:call("getCachedRewardData", self.m_rewardId)
        self.rwdData = arrayToLuaTable(rwd)
        if #self.rwdData > 0 then

            local str = "4502003" -- 4502003=可获得奖励
            if self.m_baoXiang == BaoXiangType.normal_open or self.m_baoXiang == BaoXiangType.da_open then
                str = "111122" -- 111122=已获得
            end

            local canRecieve = false 
            if self.m_baoXiang ==  BaoXiangType.da or self.m_baoXiang == BaoXiangType.normal then
                canRecieve = true
            end

            local view = HeroPveRewardShowView.create(self.rwdData, getLang(str), canRecieve, self.recieveCallback)
            PopupViewController:call("addPopupView", view)

            self.m_needOpenRewardView = false
        end
    end
end

-- 玩家打到的关卡
function PveMapNode_v2:getCurStage()
    local PveDataController = require("game.Training.PveDataController")
    local stage = PveDataController.getInstance():getCurStage()
    return stage
end

-- 当前城堡的等级
function PveMapNode_v2:getLevel()
    return math.floor((self.idx + 1) / 2)
end

function PveMapNode_v2:addAttackAni(ref)

    if not ref then
        if self.ani then
            self.ani:removeFromParent()
            self.ani = nil
        end
        return
    end

    local stage = ref:intValue()
    if tonumber(stage) ~= self:getLevel() then
        return
    end

    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 505, true)

    if self.ani then
        self.ani:removeFromParent()
        self.ani = nil
    end

    self.ani = cc.Node:create()
    self:addChild(self.ani)
    local dt = 0.1
    local frameTable = {}
    for i=1,13 do
        local frame = CCLoadSprite:call("loadResource", "DragonBattle_"..tostring(i)..".png")
        frameTable[i] = frame
    end
    local spr = CCLoadSprite:call("createSprite", "DragonBattle_0.png")
    self.ani:addChild(spr)
    local frameAnimation = cc.Animation:createWithSpriteFrames(frameTable, dt)
    local frameAnimate = cc.Animate:create(frameAnimation)
    local frameRepeat = cc.RepeatForever:create(frameAnimate)
    spr:runAction(frameRepeat)

end


function PveMapNode_v2:onCityClick(pSender, event)
    local PveDataController = require("game.Training.PveDataController")
    if PveDataController.getInstance().isAttacing then
        return
    end
    --Dprint("@@ PveMapNode_v2:onCityClick 11")

    local npcview = Drequire("game.Training.PveNpcInfoView"):create(self:getLevel())
    PopupViewController:call("addPopupView", npcview)
end

function PveMapNode_v2:onBoxClick(pSender, event)
    local PveDataController = require("game.Training.PveDataController")
    if PveDataController.getInstance().isAttacing then
        return
    end
    --Dprint("@@ PveMapNode_v2:onBoxClick")
    self:receiveReward()
end

function PveMapNode_v2:receiveReward()
    local canRecieve = false
    if self.m_baoXiang ==  BaoXiangType.da or self.m_baoXiang == BaoXiangType.normal then
        canRecieve = true
        self.recieveCallback = function()
            local cmd = Drequire("game.Training.command.PveReceiveRewardCmd"):create(self:getLevel(), function(tbl)
            --dump(tbl,"@@ PveMapNode_v2:receiveReward")
            --- {
            ---     "_cok_"      = "366188000772"
            ---     "addingTime" = "1526371644"
            ---     "infoDic" = {
            ---         "stage" = 1
            ---     }
            ---     "reward" = {
            ---         1 = {
            ---             "type"  = "7"
            ---             "value" = *MAX NESTING*
            ---         }
            ---     }
            ---     "success"    = "1"
            --- }


            -- dump("recieveCallback-------")
                if tbl.reward then
                    local rewardArr = luaTableToArray(tbl.reward)
                    PortActController:call("flyReward",rewardArr,true)
                    local rwdInfo = RewardController:call("retReward", rewardArr)
                    CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
                end

                if tbl.receiveStages then
                    local PveDataController = require("game.Training.PveDataController")
                    PveDataController.getInstance().receiveStages = tbl.receiveStages
                    self:updateView(ref)
                end

            end)
            cmd:sendAndRelease()
        end

        if PveDataController.getInstance():isInEndlessView() then
            self.recieveCallback = function() 
                PveController.getInstance():sendCmdGetEndlessReward(self:getLevel())
            end
        end
    end
        
    local group = PveDataController.getInstance().groupId
    local armyInfo = PveController.getInstance():getArmyInfo(group,self:getLevel())

    self.m_rewardId = armyInfo and armyInfo.card_reward_show

    if PveDataController.getInstance():isInEndlessView() then
        self.m_rewardId = PveDataController.getInstance():getEndlessRewardByStage(self:getLevel())
    end

    local rwd = GlobalData:call("getCachedRewardData", self.m_rewardId)
    self.rwdData = arrayToLuaTable(rwd)
    if #self.rwdData == 0 then
        GlobalData:call("checkAndRequestRewardData", self.m_rewardId)
        self.m_needOpenRewardView = true
    else

        local str = "4502003"
        if self.m_baoXiang == BaoXiangType.normal_open or self.m_baoXiang == BaoXiangType.da_open then
            str = "111122" -- 111122=已获得
        end

        local view = HeroPveRewardShowView.create(self.rwdData, getLang(str), canRecieve, self.recieveCallback)
        PopupViewController:call("addPopupView", view)
    end
end

function PveMapNode_v2:initCityState(type)

    self.ui.m_lockSprite:setVisible(false)
    self.ui.m_overSprite:setVisible(false)
    self.ui.m_nowSprite:setVisible(false)
    self.ui.m_nodeProgresss:setVisible(false)
    self.ui.m_nodeStage:setVisible(false)
    self.ui.m_nowSprite:stopAllActions()


    if type == CityType.unlock then

        self.ui.m_overSprite:setVisible(true)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_citySprite, false)
        if CCCommonUtilsForLua:isFunOpenByKey("hero_challenge_optimize") then
           self.ui.m_nodeProgresss:setVisible(false)

           --
        end       

    elseif type == CityType.attack then

        self.ui.m_nowSprite:setVisible(true)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_citySprite, false)

        local x, y = self.ui.m_nowSprite:getPosition()
        local act1 = cc.MoveTo:create(1, cc.p(x,y +20))
        local act2 = cc.MoveTo:create(1, cc.p(x, y))
        local sequene = cc.Sequence:create(act1, act2)
        local rotateforever = cc.RepeatForever:create(sequene)

        self.ui.m_nowSprite:runAction(rotateforever)

        --血条展示m_node        

        if CCCommonUtilsForLua:isFunOpenByKey("hero_challenge_optimize") then
           

             local curTroop = tonumber(PveDataController.getInstance().curTroop) 
             local maxTroop = 0

               
              local group = PveDataController.getInstance().groupId
              local armyInfo = PveController.getInstance():getArmyInfo(group,self:getLevel())             
                 
                if armyInfo and armyInfo.army then
                      local troop =  string.split(armyInfo.army, "|")
                        for k,v in pairs(troop) do
                            local  troopData = string.split(v, ";")
                            if #troopData > 2 then
                                maxTroop =  maxTroop + tonumber(troopData[2])
                            end         
                        end
                 end

                 if PveDataController.getInstance():isInEndlessView() then
                    maxTroop = PveDataController.getInstance().enemyInitArmyNum
                 end

                 if maxTroop == 0 then return end

                 self.ui.m_nodeProgresss:setVisible(curTroop > 0) 

                 local  pro = (curTroop/maxTroop >= 1) and 1 or (curTroop/maxTroop)
                 self.ui.m_proSprite:setScaleX(pro)
                 local percent = string.format("%.2f", pro*100)
                 self.ui.m_proLabel:setString(percent.."%")
        end

        if PveDataController.getInstance():isInEndlessView() then
            self.ui.m_nodeStage:setVisible(true)
            self.ui.m_stageLabel:setString(getLang("52052120") .. self.getCurStage())
        end

    elseif type == CityType.lock then

        --self.ui.m_lockSprite:setVisible(true)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_citySprite, true)

    end
end


function PveMapNode_v2:initBaoXiang(type)
    self.ui.m_boxIconNode:removeAllChildren()

    local idx = tonumber(type)
    self.m_baoXiang = idx

    if BaoXiangConfig[idx] then
        local shadow = CCLoadSprite:call("createSprite", "dtm_shadow.png")
        shadow:setScaleX(1.4)
        shadow:setPosition(-8, 15)
        self.ui.m_boxIconNode:addChild(shadow)

        local icon = BaoXiangConfig[idx].icon
        local spr = CCLoadSprite:call("createSprite", icon)
        if idx == BaoXiangType.normal_lock or idx == BaoXiangType.da_lock then
            CCCommonUtilsForLua:call("setSpriteGray", spr, true)
        end

        spr:setLocalZOrder(5)
        self.ui.m_boxIconNode:addChild(spr)

        if idx == BaoXiangType.normal or idx == BaoXiangType.da then

            local particle = ParticleController:call("createParticle", "Feedback_1")
            particle:setPositionType(1)
            self.ui.m_boxIconNode:addChild(particle)
            --Dprint("@@ initBaoXiang ---", particle)

            local prefix = "Feedback_"
            local count = 4
            for i = 2, count do
                local particle = ParticleController:call("createParticle", prefix .. i)
                particle:setPositionType(1)
                particle:setLocalZOrder(10)
                self.ui.m_boxIconNode:addChild(particle)
            end
         

        end
    end
end

return PveMapNode_v2