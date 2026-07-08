-------------------------------------------- ConsumeActivityPointCell Start --------------------------------------------
local ConsumeActivityPointCell = class("ConsumeActivityPointCell", function()
    return cc.Layer:create()
end)

function ConsumeActivityPointCell:create(idx)
    local ret = ConsumeActivityPointCell.new()
	Drequire("game.activity.consumePoint.ConsumeActivityPointCell_ui"):create(ret)
	
	local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return ret:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
        else  
            return ret:onTouchEnded(x, y)  
        end
    end
    ret.ui.m_touchlayer:setTouchEnabled(true)
    ret.ui.m_touchlayer:registerScriptTouchHandler(onTouch)
	ret.ui.m_touchlayer:setSwallowsTouches(false)
	
    return ret
end

function ConsumeActivityPointCell:refreshCell(info , idx)
	self.ui.m_curPointLbl:setString(info.rewardMax)
	self.ui.m_progress:setVisible(false)
	self.ui.m_progress:setScaleX(0)
	if tonumber(info.costPoint) < tonumber(info.rewardMax) and tonumber(info.costPoint) > tonumber(info.rewardMin) then
		local delta = tonumber(info.costPoint) - tonumber(info.rewardMin)
		local all = tonumber(info.rewardMax) - tonumber(info.rewardMin)
		local scaleX = delta /  all 
		self.ui.m_progress:setScaleX(scaleX)
		self.ui.m_progress:setVisible(true)
	elseif tonumber(info.costPoint) >= tonumber(info.rewardMax) then
		self.ui.m_progress:setVisible(true)
		self.ui.m_progress:setScaleX(1)
	end
	if info.isGet then
		self.ui.m_rewardEmptySp:setVisible(true)
		self.ui.m_rewardSp:setVisible(false)
	else
		self.ui.m_rewardEmptySp:setVisible(false)
		self.ui.m_rewardSp:setVisible(true)
	end
	self.m_isGet = info.isGet
	if info.awardId then
		self.m_awardId = info.awardId
	end
end

function ConsumeActivityPointCell:onEnter()
end

function ConsumeActivityPointCell:onExit()
end

function ConsumeActivityPointCell:onTouchBegan(x, y)
	if (isTouchInside(self.ui.m_touchlayer, x, y)) and self.m_awardId ~=nil then
		self.m_touchPoint = ccp(x, y)
		return true
	end

    return false
end

function ConsumeActivityPointCell:onTouchEnded(x, y)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
	if self.m_isGet then
		return
	else
		self:showRwdGetView()
	end
end

function ConsumeActivityPointCell:showRwdGetView()
	self.m_awardId = ""
	local rwdData = GlobalData:call("getCachedRewardData", self.m_awardId)
	rwdData = arrayToLuaTable(rwdData)
	Drequire("game.CommonPopup.RewardShowAndGetView")
	local view = RewardShowAndGetView.create(rwdData, getLang("102139"))
	if not view then 
		return 
	end
	PopupViewController:call("addPopupView", view)
end

-------------------------------------------- ConsumeActivityPointCell End --------------------------------------------

return ConsumeActivityPointCell