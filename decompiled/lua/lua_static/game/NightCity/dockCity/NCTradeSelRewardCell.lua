-- @Author: yanwei
-- @Date: 2021-05-26 17:07:47
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-26 17:07:47
-- 奖励选择cell
local NCTradeSelRewardCell = class('NCTradeSelRewardCell', cc.TableViewCell)
local NCTradeController = require('game.NightCity.control.NCTradeController')

function NCTradeSelRewardCell:create(shipInfo)
    local cell = NCTradeSelRewardCell.new()
    CCBLoadFile('NCTradeSelRewardCell', cell)
    cell:initCell(shipInfo)
    return cell
end

function NCTradeSelRewardCell:initCell(shipInfo)
    self.m_shipInfo = shipInfo
    self.m_lblSelect:setString(getLang('670068')) -- 选择
    self.m_lblSel:setString(getLang('52226949')) --52226949=当前选择
end

function NCTradeSelRewardCell:refreshCell(info, idx)
    self.m_info = info
    local itemId = info.itemId
    local itemCount = info.itemCount
    local costTime = info.costTime

    self:createItem(self.m_nodeIcon, itemId, itemCount)
    local itemInfo = ToolController:call("getToolInfoForLua",tonumber(itemId)) 
    if itemInfo then
        self.m_lblName:setString(itemInfo:call("getName"))
    end
    self.m_lblNum:setString(getLang('650221')..':'..itemCount)-- 650221=数量
    costTime = tonumber(costTime)
    self.m_lblTime:setString(getLang('52226951')..format_time(costTime)) --52226951=贸易时间:

    local isSel = info.sel
    self.m_nodeUnsel:setVisible(not isSel)
    self.m_nodeSel:setVisible(isSel)
end

function NCTradeSelRewardCell:createItem(node, itemId, count)
    node:removeAllChildren()
    if string.isNilOrEmpty(itemId) then
        return
    end
    local goods_icon = utils.makeGoodsIcon(itemId,count,RewardTypeConfig.R_GOODS,{"blankFrame.png",
        64,1,{cc.c3b(255, 255, 255),20} })
    node:addChild(goods_icon)
end

function NCTradeSelRewardCell:onClickSelect()
    NCTradeController:getInstance():reqSelect(self.m_shipInfo.uuid, self.m_info.itemId)
end

return NCTradeSelRewardCell