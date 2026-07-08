--[[ 
    领主试炼等级单元格
    2019.8.28   Awen
 ]]
local BattlePassLevelCell = class("BattlePassLevelCell",function() return CCTableViewCell:new() end)


function BattlePassLevelCell:create()
    local cell = BattlePassLevelCell.new()
    Drequire("game.activity.battlepass6.BattlePassLevelCell_ui"):create(cell)
    cell.controller = require("game.activity.battlepass6.BattlePassController").getInstance()
    return cell	
end

function BattlePassLevelCell:refreshCell(info, idx)
    self.v_level = info.level
    self._canGetList = {}
    self.info = info
    -- 进度
    self.ui.m_sprProgress:setScaleY(self.controller.level >= info.level and 1 or 0)

    -- 等级背景图
    self.ui.m_sprPass:setVisible(self.controller.level > info.level)
    self.ui.m_sprCur:setVisible(self.controller.level == info.level)    
    self.ui.m_sprAfter:setVisible(self.controller.level < info.level)  
    
   
    if info.isLoopLevel then    -- 循环关卡
        -- 等级
        self.ui.m_labelLevel:setString("x" .. (info.level - self.controller.maxLevel) or 0)
        self.ui.m_labelLevel:setColor((self.controller.level >= info.level) and cc.c3b(0, 0, 0) or cc.c3b(255, 255, 255))
        self.ui.m_labelLevel:setPositionX(0)
        
        -- 积分
        self.ui.m_labelPoint:setString(info.point)
        self.ui.m_nodePoint:setVisible(info.point > 0)
    else    -- 普通关卡
        -- 等级
        self.ui.m_labelLevel:setString(info.level)
        self.ui.m_labelLevel:setColor((self.controller.level >= info.level) and cc.c3b(0, 0, 0) or cc.c3b(255, 255, 255))
        if info.level == 1 or (info.level > 9 and info.level < 20) then
            self.ui.m_labelLevel:setPositionX(-3)
        else
            self.ui.m_labelLevel:setPositionX(0)
        end
        
        -- 积分
        self.ui.m_labelPoint:setString(info.curLevelPoint)
        self.ui.m_nodePoint:setVisible(info.curLevelPoint > 0)
    end

    -- 奖励
    for i,v in ipairs(info.rewards or {}) do
        if v.itemId then
            if v.state == 1 then
                table.insert(self._canGetList, i - 1)
            end

            self.ui["m_nodeReward" .. i]:setVisible(true)
            self.ui["m_nodeGet" .. i]:setVisible(v.state == 1)      --1：已解锁还未领
            self.ui["m_btnGet" .. i]:setEnabled(v.state == 1)
            self.ui["m_nodeHasGet" .. i]:setVisible(v.state == 2)   --2：已领过
            CCCommonUtilsForLua:setSpriteGray(self.ui["m_sprItemBg" .. i], v.state == 2)

            self.ui["m_nodeItem" .. i]:removeAllChildren()
            local node = cc.Node:create()
            self.ui["m_nodeItem" .. i]:addChild(node)
            local itemData = {}
            itemData.type = v.type
            itemData.itemId = v.itemId
            itemData.num = v.itemNum
            itemData.hot = v.hot
            itemData.txtBg = true
            local itemNumLabel = cc.Label:createWithSystemFont("", "Helvetica", 24, cc.size(0.0,0))
            self.ui["m_nodeItem" .. i]:addChild(itemNumLabel)
            itemNumLabel:setAnchorPoint(1, 0.5)
            itemNumLabel:setPosition(cc.p(48,-40))
            LibaoCommonFunc.createItemInfoShow(itemData, node, 105, nil, itemNumLabel, nil, true)
            
            -- 特效
            if itemData.hot then
                local params = {}
                params.tblParticles ={"DragonCristal_4_0.plist","DragonCristal_4_1.plist","DragonCristal_4_2.plist"}
                params.tblPositions = {cc.p(0,0),cc.p(0,0),cc.p(0,0)}
                params.isCreateNewParNode = true
                params.scale =1
                self.ui["m_nodeItem" .. i]:addChild(createParticlesNode(params))
            end
        else
            self.ui["m_nodeReward" .. i]:setVisible(false)
        end
    end

    -- 锁按钮
    self.ui.m_btnLock2:setVisible(not self.controller.isVipUnlock)
    self.ui.m_btnLock3:setVisible(not self.controller.isSuperVipUnlock)
end

-- 点击领取
function BattlePassLevelCell:onClickBtnGet(pSender, event)
    if self.controller.curTag < 0 then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        if CCCommonUtilsForLua:isFunOpenByKey("battlepass_one_click") then
            self.controller:reqGetLevelMultRewardBatch()
            return
        end

        if CCCommonUtilsForLua:isFunOpenByKey("battlepass_batch") then
            if self.info.isLoopLevel then 
                for i = 1, 3 do
                    self.ui["m_btnGet" .. i]:setEnabled(false)
                end                                 
                self.controller:reqGetLoopLevelMultReward(4, self.info.colectLevels)
            else
                if not table.isNilOrEmpty(self._canGetList) then
                    for i = 1, 3 do
                        self.ui["m_btnGet" .. i]:setEnabled(false)
                    end                                 
                    self.controller:reqGetLevelMultReward(4, self.v_level, self._canGetList)
                end
            end
        else
            if self.info.isLoopLevel then
                self.controller:reqGetLoopLevelMultReward(1, self.info.colectLevels, pSender:getTag())
            else
                pSender:setEnabled(false)
                self.controller:reqGetLevelReward(1, self.v_level, pSender:getTag())
            end            
        end
    end
end

-- 点击锁
function BattlePassLevelCell:onClickBtnLock()
    if self.controller.curTag < 0 then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        local view = Drequire("game.activity.battlepass6.BattlePassPayView").create()
        PopupViewController:addPopupView(view) 
    end
end

return BattlePassLevelCell