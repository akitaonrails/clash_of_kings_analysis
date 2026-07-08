--[[
    龙塔扫荡结果单元格
	2019.7.18	Awen
 ]]

local DragonTowerSweepResultCell = class("DragonTowerSweepResultCell", function()
    return cc.Layer:create()
end)
local EFFECT_VALUE_DRAGON_TOWER = 6000 --付费用：龙塔试炼（含扫荡）奖励提高

function DragonTowerSweepResultCell.create()
    local ret = DragonTowerSweepResultCell.new()
    Drequire("game.NewDragon.DragonTowerSweepResultCell_ui"):create(ret)
    return ret
end

function DragonTowerSweepResultCell:refreshCell(info , idx)
    self.ui.m_firstNodeItems:removeAllChildren()
    self.ui.m_layerNodeItems:removeAllChildren()

    if info.last then
        self.ui.m_allNode:setVisible(false)
        return
    end
    self.ui.m_allNode:setVisible(true)

    --169011=第{0}层
    self.ui.m_labelTitle:setString(getLang("169011", info.layerindex))

    -- 幸运日
    local _isLuckyDay = false
    if CCCommonUtilsForLua:isFunOpenByKey("dragon_tower_reward") then
        local _act = ActivityController:call("getActObj", "57120")
        if _act then
            local _wtime = getWorldTime();
            _isLuckyDay = _act:getProperty("startTime") < _wtime and _act:getProperty("endTime") > _wtime
        end
    end
    
    -- 周卡特权
    local eValue = 1
    if (CCCommonUtilsForLua:isFunOpenByKey("status_card")) then
        local effctValue = CCCommonUtilsForLua:call("getEffectValueByNum", EFFECT_VALUE_DRAGON_TOWER)
        if (effctValue > 0) then
            eValue = 1 + effctValue / 100.0
        end
    end

    info.first = info.first or {}
    info.awards = info.awards or {}

    self.ui.m_firstNode:setVisible(#info.first > 0)
    self.ui.m_layerNode:setVisible(#info.awards > 0)

    self.ui.m_firstTitle:setString(getLang("169019"))
    self.ui.m_layerTitle:setString(getLang("134025"))

    local function addItem(reward, rnode)
        for i,v in ipairs(reward) do
            local node = CCNode:create()
            LibaoCommonFunc.createRewardItemInfo(v, node, 80, nil, nil, nil, true)
            local index = i - 1
            node:setPosition(cc.p(50 + 90 * (index % 7), -40 - math.floor(index / 7) * 85))

            -- 右下角数量
            local label = CCLabel:create()
            label:setAnchorPoint(cc.p(1, 0.5))
            label:setSystemFontSize(20)
            label:setString("x"..(v.value.num or v.value.rewardAdd))
            label:setColor(cc.c3b(220, 195, 161))
            label:setPosition(cc.p(40, -30))
            node:addChild(label)

            local fBonus = 1
            if (_isLuckyDay) then
                local _itemId = v.value.id or v.value.itemId
                local bonus = DragonTowerController:call("getInstance"):call("getLuckyDayBonus", _itemId)
                fBonus = tonumber(bonus) or 0
                if (fBonus < 1) then
                    fBonus = 1
                end
            end
            -- 显示额外的奖励
            local fAddition = eValue * fBonus;
            if (fAddition > 1) then
                local sAddition = atoi(fAddition);

                local addLabel = cc.LabelBMFont:create("x" .. sAddition, "pve_fnt_boss.fnt")
                
                if (addLabel ~= nil) then
                    node:addChild(addLabel)
                    addLabel:setPosition(cc.p(20, 30))
                    
                    if v.tag == nil then
                        v.tag = 0
                        local delay = cc.DelayTime:create(0.01)
                        local scale1 = cc.ScaleTo:create(0, 1.2)
                        local scale2 = cc.ScaleTo:create(1, 0.5)

                        local function laFunc()
                            local scale1 = cc.ScaleTo:create(0.8, 2)
                            local scale2 = cc.ScaleTo:create(0.2, 1)
                            label:runAction(cc.Sequence:create(scale1, scale2))
                        end
                        local funcall1= cc.CallFunc:create(laFunc)
                        addLabel:runAction(cc.Sequence:create(delay, scale1, scale2, funcall1))
                    else
                        addLabel:setScale(0.5)
                    end
                end
            end

            rnode:addChild(node)
        end
    end

    local addHeight = 0
    if #info.first > 0 then 
        addHeight = addHeight + 30 + math.ceil(#info.first  / 7)  * 85 
        addItem(info.first, self.ui.m_firstNodeItems) 
    end

    if #info.awards > 0 then 
        self.ui.m_layerNode:setPositionY(-addHeight)
        addHeight = addHeight + 30 + math.ceil(#info.awards  / 7)  * 85 
        addItem(info.awards, self.ui.m_layerNodeItems) 
    end

    self.ui.m_allNode:setPosition(0, addHeight)
end


return DragonTowerSweepResultCell