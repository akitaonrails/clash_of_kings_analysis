--[[
    FreyrShipCell
    神器活动 Cell
]]

local PARTICLE_TAG = 100000

local FreyrShipController = require("game.WelfareIntegrate.FreyrShip.FreyrShipController")

local FreyrShipCell = class("FreyrShipCell", function()
    return cc.Layer:create()
end)

function FreyrShipCell:create(idx)
    local view = FreyrShipCell.new()
    Drequire("game.WelfareIntegrate.FreyrShip.FreyrShipCell_ui"):create(view, 0)
    if view ~= nil and view:initView() then
        return view
    end
end

function FreyrShipCell:initView()

    return true
end

function FreyrShipCell:refreshCell(cellInfo , idx)
    self.m_data = cellInfo

    if not self.m_data then
        return
    end

    --[[
        (String) id 任务的配置id
        (long) num 已完成的数量
        (long) targetNum 完成任务所需目标值
        (Sting) rewardId 奖励id
        (long) status 任务状态，0-未达到领奖条件，1-达到条件能领奖，2-已领取奖励
    ]]
    self.m_data.num = atoi(self.m_data.num)
    self.m_data.targetNum = atoi(self.m_data.targetNum)
    local config = self.m_data.config
    self.ui.m_nameLabel:setString(getLang(config.name))
    self.ui.m_desLabel:setString(getLang(config.desc, self.m_data.targetNum))
    self.ui.m_numLabel:setString(string.format("%d/%d", self.m_data.num, self.m_data.targetNum))
    self.ui.m_numLabel:setPositionX(self.ui.m_nameLabel:getPositionX() + self.ui.m_nameLabel:getContentSize().width + 20)

    local partNode = self.ui.m_particleRoot:getChildByTag(PARTICLE_TAG)
    if partNode then
        partNode:setVisible(false)
    end

    local status = atoi(self.m_data.status)
    if status == 0 then -- 未达到领奖条件
        self.ui.m_numLabel:setColor(cc.c3b(204, 38, 16))
        self.ui.m_boxSprite:setSpriteFrame(CCLoadSprite:loadResource("fulei_bukelingqu.png"))
    elseif status == 1 then -- 能领奖
        self.ui.m_numLabel:setColor(cc.c3b(36, 162, 74))
        self.ui.m_boxSprite:setSpriteFrame(CCLoadSprite:loadResource("fulei_kelingqu.png"))

        -- 添加粒子
        if not partNode then
            local params = {}
            params.tblParticles ={"DragonCristal_4_0.plist","DragonCristal_4_1.plist","DragonCristal_4_2.plist"}
            params.tblPositions = {cc.p(0,0),cc.p(0,0),cc.p(0,0)}
            params.isCreateNewParNode = true
            params.scale =1
            local particleNode = createParticlesNode(params)
            particleNode:setTag(PARTICLE_TAG)
            self.ui.m_particleRoot:addChild(particleNode)
        else
            partNode:setVisible(true)
        end
    else -- 已领取奖励
        self.ui.m_numLabel:setColor(cc.c3b(36, 162, 74))
        self.ui.m_boxSprite:setSpriteFrame(CCLoadSprite:loadResource("fulei_recieved.png"))
    end
end

function FreyrShipCell:onClickGetBtn()
    local canGetReward = self.m_data.num >= self.m_data.targetNum
    if canGetReward then
        if atoi(self.m_data.status) == 1 then
            FreyrShipController.getInstance():getTaskReward(self.m_data.id)
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("10200063")) --10200063=当前奖励已经领取，无法再次领取
        end
    else
        local view = Drequire("commonView.RewardListShowView"):create({
            rewardId = self.m_data.rewardId, 
            reward = arrayToLuaTable(GlobalData:call("getCachedRewardData", self.m_data.rewardId)), 
        })
        PopupViewController:call("addPopupView", view)
    end
end

function FreyrShipCell:onClickGotoBtn()
    -- self.m_data.task_go_type 跳转类型
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(self.m_data.config.task_go_type, self.m_data.config.task_go)
end

return FreyrShipCell