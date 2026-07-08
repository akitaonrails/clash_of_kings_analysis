-- @Author: yanwei
-- @Date: 2021-05-07 15:48:18
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-07 15:48:18
-- 抽奖概率cell
local HeroBadgeLuckyDrawRateCell = class('HeroBadgeLuckyDrawRateCell', CCTableViewCell)
local HeroBadgeItemBase = Drequire('game.hero.badge.HeroBadgeItemBase')
function HeroBadgeLuckyDrawRateCell:create(  )
	local view = HeroBadgeLuckyDrawRateCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"HeroBadgeLuckyDrawRateCell.ccbi",0,nil,true,{
    })
	if view:initView() then
		return view
	end
end

function HeroBadgeLuckyDrawRateCell:initView()
    return true
end

function HeroBadgeLuckyDrawRateCell:refreshCell(info, idx, selects)
    self.m_info = info
    self.m_selects = selects

    self.ui.m_nodeRoot1:setVisible(false)
    self.ui.m_nodeRoot2:setVisible(false)
    if info.title then
        self.ui.m_nodeRoot1:setVisible(true)
        local color = info.color
        local angle = -90
        if selects[color] then
            angle = 0
        end
        self.ui.m_sprArrow:setRotation(angle)
        local tabStr = {
            getLang(HeroBadgeItemBase:getColorDialog(color)),
            string.format("%.3f%%~%.3f%%", info.min*100, info.max*100)
        }
        self.ui.m_labelTitle:setString(table.concat(tabStr, ' '))
        local lblColor = HeroBadgeItemBase:getCCColor(color)
        self.ui.m_labelTitle:setColor(lblColor)
    else
        self.ui.m_nodeRoot2:setVisible(true)
        local nameDialog
        if info.poolInfo.item_type == "1" then
            nameDialog = info.itemInfo.name
        elseif info.poolInfo.item_type == "2" then
            nameDialog = CCCommonUtilsForLua:call("getPropById", info.poolInfo.itemid, "name")
        end
        self.ui.m_labelName:setString(getLang(nameDialog))
        self.ui.m_labelRate:setString(string.format("%.3f%%", info.rate*100))
    end
end

function HeroBadgeLuckyDrawRateCell:cellTouched(tab, cell)
    local color = self.m_info.color
    color = tonumber(color)
    self.m_selects[color] = not self.m_selects[color]
end

return HeroBadgeLuckyDrawRateCell