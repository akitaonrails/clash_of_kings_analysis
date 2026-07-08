--码头航海贸易 奖励选择cell
local SeaTradeRewardCell = class('SeaTradeRewardCell', cc.TableViewCell)
local SeaTradeCtl = require('game.SeaTrade.SeaTradeCtl'):getInstance()

function SeaTradeRewardCell:create(shipInfo)
    local cell = SeaTradeRewardCell.new()
    Drequire("game.SeaTrade.SeaTradeRewardCell_ui"):create(cell, 0)
    return cell
end
function SeaTradeRewardCell:refreshCell(info, idx)
    self.m_info = info
    local itemId = info.itemId
    local itemCount = info.itemCount
    local costTime = info.costTime

    self:createItem(self.ui.m_nodeIcon, itemId, itemCount)
    local itemInfo = ToolController:call("getToolInfoForLua",tonumber(itemId)) 
    if itemInfo then
        self.ui.m_lblName:setString(itemInfo:call("getName"))
    end
   
    costTime = format_time(tonumber(costTime))
    --self.m_lblTime:setString(getLang('52226951')..format_time(costTime)) --52226951=贸易时间:
    self:setTimeTxt(costTime)
    local isSel = info.isSelect
    self.ui.m_btnSelect:setVisible(not isSel)
    self.ui.m_nodeSel:setVisible(isSel)
end
function SeaTradeRewardCell:setTimeTxt(costTime)
    --52226951=贸易时间:
    local textFomat1 = "<s 18><c c9c9c9ff>"
    local textFomat2 = "<c f8b71cff>"
    local tempLb = cc.Label:createWithSystemFont(textFomat1..getLang("52226951")..costTime, "Helvetica", 18)
    local width = math.min(tempLb:getContentSize().width,350)
    local text = textFomat1..getLang("52226951")..textFomat2..costTime
    local contentLabel = IFHyperlinkText:call("create",text,cc.size(width,0), false, false)
    contentLabel:setAnchorPoint(ccp(0, 0.5))
    contentLabel:setPosition(0, 0)
    self.ui.m_nodeTime:removeAllChildren()
    self.ui.m_nodeTime:addChild(contentLabel)
end

function SeaTradeRewardCell:createItem(node, itemId, count)
    node:removeAllChildren()
    if string.isNilOrEmpty(itemId) then
        return
    end
    local goods_icon = utils.makeGoodsIcon(itemId,count,RewardTypeConfig.R_GOODS,{"blankFrame.png",
        64,1,{cc.c3b(255, 255, 255),15} })
    node:addChild(goods_icon)
    local lbbg = CCLoadSprite:createSprite("W_tongyongjianbian01.png")
    goods_icon:addChild(lbbg,1)
    lbbg:setAnchorPoint(1,0)
    lbbg:setPosition(ccp(32,-32))
    lbbg:setColor(ccc3(0,0,0))
    lbbg:setFlipX(true)
    lbbg:setScale(1,0.9)
end

function SeaTradeRewardCell:onClickSelect()
    SeaTradeCtl:getEvent('MSG_SEATRADE_SELECT'):emit( self.m_info.itemId)
end

return SeaTradeRewardCell