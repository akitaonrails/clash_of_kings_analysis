--[[
    BargainKingSelectCell
    砍价王-商品选择-Cell
]]

local BargainKingSelectCell = class("BargainKingSelectCell",  cc.TableViewCell)

function BargainKingSelectCell:create(goodsData, idx)
    local view = BargainKingSelectCell.new()
    Drequire("game.FestivalActivities.BargainKing.BargainKingSelectCell_ui"):create(view, 0)
    if view ~= nil and view:initView(goodsData, idx) then
        return view
    end
end

function BargainKingSelectCell:initView(goodsData, idx)
    self.m_control = require("game.FestivalActivities.BargainKing.BargainKingController").getInstance()
    self:setData(goodsData, idx)
    return true
end

function BargainKingSelectCell:setData(goodsData, idx)
    self.m_data = goodsData
    self.m_idx = idx

    if not self.m_data then
        return
    end

    --[[
        id          String  id
        costPrice   int     原价
        minPrice    int     最低价
        rewardId    String  道具奖励id
    ]]

    -- 显示图标
    self:refreshIcon()
    self.ui.m_orginPrice:setString(self.m_data.costPrice)
    self.ui.m_minPrice:setString(self.m_data.minPrice)
    local rate = atoi(self.m_data.minPrice) / atoi(self.m_data.costPrice) * 100
    self.ui.m_hotTxt:setString(string.format("%.0f%%", rate))
end

function BargainKingSelectCell:onEnter()
    registerScriptObserver(self, self.refreshIcon, "MSG_GET_REWARD_DETAIL_BACK")
end

function BargainKingSelectCell:onExit()
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function BargainKingSelectCell:refreshIcon()
    local reward = GlobalData:call("getCachedRewardData", tostring(self.m_data.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData",self.m_data.rewardId)
	else
        local rewardArr = arrayToLuaTable(reward)
        if #rewardArr > 0 then
            local rewardData = rewardArr[1]
            self.ui.m_countLabel:setString(rewardData.value.num)

            local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(rewardData.value.id))
            if tinfo then
                self.ui.m_nameLabel:setString(tinfo:call("getName"))
            end

            self.ui.m_iconNode:removeAllChildren()
            LibaoCommonFunc.createDataItemTouchNode({
                itemData = {
                    type = 0,
                    itemId = rewardData.value.id,
                    num = atoi(rewardData.value.num)
                },
                iconNode = self.ui.m_iconNode,
                iconSize = 94,
                numLabel = nil,
                -- beTouch = true,   默认可以触摸
                -- touchParentNode = self.ui.m_iconBg,
            })
        end
    end
end

function BargainKingSelectCell:onSelectButtonClick()
    self.m_control:addGood2TempList(self.m_data.nBoxIdx, self.m_data.id)
    CCSafeNotificationCenter:postNotification("BargainKingSelectView:onCloseButtonClick")
end

return BargainKingSelectCell