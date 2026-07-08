
local allianceHelpRewardsCell = class("allianceHelpRewardsCell", function()
    return cc.Layer:create()
end)

function allianceHelpRewardsCell:create(idx)
    local ret = allianceHelpRewardsCell.new()
    ret:initSelf()
    require("game.allianceSignHelp.allianceHelpRewardsCell_ui"):create(ret)
    return ret
end

function allianceHelpRewardsCell:initSelf( ... )
	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self:registerScriptTouchHandler(onTouch)
end

function allianceHelpRewardsCell:refreshCell(info , idx)
	-- dump(info,"allianceHelpRewardsCell:refreshCell+++"..idx)
    if not info then 
        return
    end
    self.info = info
    self.cellIdx = idx
    local itemData = {
                type = 0,
                itemId = info.goodsId,
                num = info.count
            }
    -- function LibaoCommonFunc.createItemInfoShow(itemData, iconNode, iconSize, nameLabel, numLabel, nameWithNum, beTouch, touchParentNode, touchIcon)
    local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconNode, 70, nil, self.ui.m_numLabel,false,true)
end

function allianceHelpRewardsCell:onTouchBegan( x, y )
	-- dump("allianceHelpRewardsCell:onTouchBegan+++")
	return false
end

function allianceHelpRewardsCell:onTouchMoved(x, y)
    -- dump(" allianceHelpRewardsCell:onTouchMoved+++")
end

function allianceHelpRewardsCell:onTouchEnded( x, y )
	-- dump(self.touchItemIndex,"allianceHelpRewardsCell:onTouchEnded+++")
end

return allianceHelpRewardsCell