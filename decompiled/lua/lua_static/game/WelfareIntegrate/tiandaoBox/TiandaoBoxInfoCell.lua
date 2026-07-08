--[[
    TiandaoBoxInfoCell
    天道宝箱奖励项Cell
]]

local TiandaoBoxInfoCell = class("TiandaoBoxInfoCell",  cc.TableViewCell)

function TiandaoBoxInfoCell:create(reward, idx)
    local view = TiandaoBoxInfoCell.new()
    Drequire("game.WelfareIntegrate.tiandaoBox.TiandaoBoxInfoCell_ui"):create(view, 0)
    if view ~= nil and view:initView(reward, idx) then
        return view
    end
end


function TiandaoBoxInfoCell:initView(reward, idx)
    self:setData(reward , idx)
    return true
end

function TiandaoBoxInfoCell:setData(reward, idx)
    -- dump(reward, "TiandaoBoxInfoCell reward")
    self.m_data = reward
    self.m_idx = idx

    if not self.m_data then
        return
    end

    -- 显示图标（带tip）
    self.ui.m_rewardNode:removeAllChildren()
    LibaoCommonFunc.createDataItemTouchNode({
        itemData = {
            type = 0,
            itemId = self.m_data,
            -- num = 1
        },
        iconNode = self.ui.m_rewardNode,
        iconSize = 100,
        numLabel = nil,
        -- beTouch = true,   默认可以触摸
        -- touchParentNode = self.ui.m_iconBg,
    })
end


return TiandaoBoxInfoCell