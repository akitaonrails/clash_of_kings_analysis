--[[ 
    装备宝石：宝石图鉴组单元格
    @author: Awen
    @date: 2020-08-18
 ]]
local EquipmentGemBuffGroupCell = class("EquipmentGemBuffGroupCell", function() return cc.Layer:create() end)

function EquipmentGemBuffGroupCell:create()
    local view = EquipmentGemBuffGroupCell.new()
    Drequire("game.equipment.gem.EquipmentGemBuffGroupCell_ui"):create(view)
    view:initView()
    return view
end

function EquipmentGemBuffGroupCell:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function EquipmentGemBuffGroupCell:refreshCell(info, idx)
    self.data = info
    -- 标题
    if info.type == "1" then
        self.ui.m_labelName:setString(getLang(info.desc, string.format("%s%%", info.param)))
    else
        self.ui.m_labelName:setString(getLang(info.desc, info.param))
    end

    -- 进度
    local max = #info.gems
    local process = math.min(info.process, max)
    self.ui.m_labelProcess:setString(getLang("133266", process, max))  --133266=进度:{0}/{1}
    if process >= max then
        self.ui.m_labelName:setColor(cc.c3b(0, 255, 255))
        self.ui.m_labelProcess:setColor(cc.c3b(0, 255, 255))
    else
        self.ui.m_labelName:setColor(cc.c3b(236, 220, 170))
        self.ui.m_labelProcess:setColor(cc.c3b(150, 58, 58))
    end

    -- 奖励
    if info.collect_type == "2" then    -- 带奖励
        self.ui.m_labelName:setPositionX(60)
        self.ui.m_sprReward:setVisible(true)
        self:setReward()
    else
        self.ui.m_labelName:setPositionX(10)
        self.ui.m_sprReward:setVisible(false)
        self.ui.m_nodeParticle:setVisible(false)
    end

    -- 宝石
    self.ui:setTableViewDataSource("m_tableView", info.gems)
    self.ui.m_tableView:setTouchEnabled(false)
    self.ui.m_tableView:setTouchEnabled(true)
end

function EquipmentGemBuffGroupCell:setReward()
    local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()   
    self.status = atoi(EquipmentGemController:getGemGroupInfo(self.data.id))
    if self.status < 0 then
        return
    end
    
    -- 0:不能领奖 1:可以领奖 2:已领奖
    local sprName = self.status == 2 and "quest_box.png" or "item302.png"
    local sprFrame = CCLoadSprite:call("getSF", sprName)
    self.ui.m_sprReward:setSpriteFrame(sprFrame)
    CCCommonUtilsForLua:setSpriteGray(self.ui.m_sprReward, self.status == 0)
    CCCommonUtilsForLua:call('setSpriteMaxSize', self.ui.m_sprReward, 50)
    if self.status == 1 then
        self.ui.m_nodeParticle:setVisible(true)
        if self.ui.m_nodeParticle:getChildrenCount() == 0 then
            local particle = ParticleController:call("createParticle", "Feedback_1")
            particle:setContentSize(cc.size(1000, 1000))
            particle:setPositionType(1)
            self.ui.m_nodeParticle:addChild(particle)
        end
    else
        self.ui.m_nodeParticle:setVisible(false)
    end
end

function EquipmentGemBuffGroupCell:updateBox(param)
    local id = param:getCString()
    if id == self.data.id then
        self:setReward()
    end
end

function EquipmentGemBuffGroupCell:onEnter()
    registerScriptObserver(self, self.updateBox, "EquipmentGemBuffGroupCell:updateBox")
end

function EquipmentGemBuffGroupCell:onExit()
    unregisterScriptObserver(self, "EquipmentGemBuffGroupCell:updateBox")
end

function EquipmentGemBuffGroupCell:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_sprReward, x, y) then
        self.touchX = x
        self.touchY = y
        return true
    end

    return false
end

function EquipmentGemBuffGroupCell:onTouchMoved(x, y)
end

function EquipmentGemBuffGroupCell:onTouchEnded(x, y)
    if isTouchInsideVis(self.ui.m_sprReward, x, y) then
        if ccpDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) < 10 then
            if self.data.collect_type == "2" then    -- 带奖励
                if self.status == 1 then    --可以领奖
                    require("game.equipment.gem.EquipmentGemCommand").reqBookReward(self.data.id)
                else
                    local view = Drequire("commonView.RewardListShowView"):create({
                        rewardId = self.data.reward, 
                        reward = arrayToLuaTable(GlobalData:call("getCachedRewardData", self.data.reward)), 
                        titleName = getLang("101526")   --101526=随机奖励
                    })
                    PopupViewController:call("addPopupView", view)
                end
            end
        end
    end
end

return EquipmentGemBuffGroupCell