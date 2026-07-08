
local allianceSignHelpCell = class("allianceSignHelpCell", function()
    return cc.Layer:create()
end)

function allianceSignHelpCell:create(idx)
    local ret = allianceSignHelpCell.new()
    ret:initSelf()
    require("game.allianceSignHelp.allianceSignHelpCell_ui"):create(ret)
    return ret
end

function allianceSignHelpCell:initSelf( ... )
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

-- "id"      = "30050060"
-- "reward"  = "251467"
-- "rwdList" = {
--     1 = {
--         "type"  = "7"
--         "value" = {
--             "id"  = "2098
--             "num" = "600"
--         }
--     }
--     2 = {
--         "type"  = "7"
--         "value" = {
--             "id"  = "2002
--             "num" = "2"
--         }
--     }
-- }
-- "score"   = "1;6"
-- "title"   = "4510048"
-- 4510012=累积{0}天以上
-- 4510011=累积{0}到{1}天
function allianceSignHelpCell:refreshCell(info , idx)
	-- dump(info,"allianceSignHelpCell:refreshCell+++"..idx,10)
    if not info then 
        return
    end
    self.info = info
    self.cellIdx = idx

    local function getDayTip( score )
    	local dayTip = ""
    	local days = string.split(score,";")
	    if days and #days >= 2 then
	        dayTip = _lang_2("4510011", days[1],days[2])	
	    elseif days and #days == 1 then 
	        dayTip = _lang_1("4510012", days[1])
	    end
	    return dayTip
    end 

    local function getRewards( reward )
    	local tblRewards={}
    	if reward then
	    	for k, item in pairs(reward) do
				local data = {}
				data.goodsId = item.value.id
				data.count = item.value.num
				table.insert(tblRewards, data)
	    	end
	    end
	    return tblRewards
    end

    local dayTip = getDayTip(info.score)
    self.ui.m_desLabel:setString(dayTip) 
    local tblRewards = getRewards(info.rwdList)
    self.ui:setTableViewDataSource("m_rewardTableView", tblRewards)
end

function allianceSignHelpCell:onTouchBegan( x, y )
	-- dump("allianceSignHelpCell:onTouchBegan+++")
	return false
end

function allianceSignHelpCell:onTouchMoved(x, y)
    -- dump(" allianceSignHelpCell:onTouchMoved+++")
end

function allianceSignHelpCell:onTouchEnded( x, y )
	-- dump(self.touchItemIndex,"allianceSignHelpCell:onTouchEnded+++")
end

return allianceSignHelpCell