local DuoBaoActivityLiBaoCell = class("DuoBaoActivityLiBaoCell",
    function()
        return cc.Layer:create()
    end
)
DuoBaoActivityLiBaoCell.__index = DuoBaoActivityLiBaoCell

function DuoBaoActivityLiBaoCell:create(idx)
    local ret = DuoBaoActivityLiBaoCell.new()
    Drequire("game.activity.DuoBaoActivity.DuoBaoActivityLiBaoCell_ui"):create(ret)
    return ret
end

  -- 1 = {
  --     "libaoId"    = "760377"
  --     "libaoScore" = "1"
  -- }
  -- 2 = {
  --     "libaoId"    = "762416"
  --     "libaoScore" = "50"
  -- }
  -- 3 = {
  --     "libaoId"    = "762138"
  --     "libaoScore" = "200"
  -- }
function DuoBaoActivityLiBaoCell:refreshCell(info , idx)
	-- dump(info,"DuoBaoActivityLiBaoCell:refreshCellm+++")
	if not info then 
		return
	end
    self.info = info
    for k=1, #info do 
        local libaoNode = self.ui["m_libaoNode"..k]
        local picNode = self.ui["m_iconBoxNode"..k]
        local boxLabel = self.ui["m_boxLabel"..k]
        local boxButton = self.ui["m_boxButton"..k]

        if libaoNode and picNode and boxLabel and boxButton then
            picNode:removeAllChildren() 
            libaoNode:setVisible(true)
            boxLabel:setString(getLang("176348",info[k].libaoScore))	-- 176348=幸运值+{0}
            
            local particle = ParticleController:call("createParticle", "richangfulibaoxiang3fx1") 
            if particle then 
                picNode:addChild(particle)
            end
            particle = ParticleController:call("createParticle", "richangfulibaoxiang3fx2") 
            if particle then 
                picNode:addChild(particle)
            end

            local spr = nil
		    local icon = CCLoadSprite:call("getSF", "baoxiang3.png")
		    if icon ~= nil then 
		        spr = CCLoadSprite:call("createSprite", "baoxiang3.png")
		    else
		        spr = CCLoadSprite:call("createSprite", "bigSell_kai.png")
		    end
		    if spr then 
		        spr:setScale(0.8)
		        picNode:addChild(spr)
		        spr:setPositionX(-5)
		    end

 			particle = ParticleController:call("createParticle", "richangfulibaoxiang3_star") 
            if particle then 
                picNode:addChild(particle)
            end
            local itemData = LiBaoController.getInstance():getGoldExchangeItemById(self.info[k].libaoId)
            -- dump(self.info[k].libaoId,"libao id+++")
            -- dump(itemData,"libao data+++")
            if itemData  then 
            	local dollor = LuaController:call("getDollarString", "", itemData.product_id)
	            CCCommonUtilsForLua:setButtonTitle(boxButton, dollor)
	            self.info[k].item = itemData.item
	        else 
	        	-- dump("error, libao not found+++"..self.info[k].libaoId)
            end
        end
    end

    for k=#info+1, 3 do 
        local libaoNode = self.ui["m_libaoNode"..k]
        if libaoNode then 
            libaoNode:setVisible(false)
        end
    end
end

function DuoBaoActivityLiBaoCell:onTouchBegan(x, y)
    -- dump(" DuoBaoActivityLiBaoCell:onTouchBegan ~~~~~ ")
    self.touchType = nil
    self.touchNode = nil
    self.touchX = 0
    self.touchY = 0
    for k=1, #self.info do
        local libaoNode = self.ui["m_libaoNode"..k]
    	if libaoNode and touchInside(libaoNode, x, y) then 
    		self.touchType = k
    		self.touchNode = libaoNode
    		self.touchX = x
    		self.touchY = y
    		return true
    	end
    end
    return false
end

function DuoBaoActivityLiBaoCell:onTouchMoved(x, y)
    -- dump(" DuoBaoActivityLiBaoCell:onTouchMoved ~~~~~ ")
    if self.touchType and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 10 then
        self.touchType = nil
    	self.touchNode = nil
    end
end

function DuoBaoActivityLiBaoCell:onTouchEnded(x, y)
    -- dump(" DuoBaoActivityLiBaoCell:onTouchEnded ~~~~~ ")
    if self.touchType and self.info[self.touchType] and self.touchNode then
        if touchInside(self.touchNode, x, y) then
        	local libaoInfo = self.info[self.touchType]
        	if libaoInfo and libaoInfo.item then
        		-- dump(libaoInfo.item,"libaoInfo.item+++")
        		local item= libaoInfo.item--"200333;1|200303;1|200323;1|200313;1|200206;100|210090;3000"
            	local view = Drequire("game.WelfareIntegrate.dailyRecharge.rewardDetail.DailyRechargeDetailView"):create(item)
            	PopupViewController:addPopupView(view)
        	end
        end
    	self.touchNode = nil
        self.touchType = nil
    end
end

function DuoBaoActivityLiBaoCell:onBoxButtonClick1()
  	self:buyLiBao(1)
end

function DuoBaoActivityLiBaoCell:onBoxButtonClick2()
  	self:buyLiBao(2)
end

function DuoBaoActivityLiBaoCell:onBoxButtonClick3()
  	self:buyLiBao(3)
end

function DuoBaoActivityLiBaoCell:buyLiBao(btnIndex)
	local libaoInfo = self.info[btnIndex]
	if not libaoInfo or not libaoInfo.libaoId then
		return
	end
    self.buyLibaoId = libaoInfo.libaoId
	LiBaoController.getInstance():callPayment(libaoInfo.libaoId)
end

function DuoBaoActivityLiBaoCell:payFinished()
	-- dump("DuoBaoActivityLiBaoCell:payFinished+++")
 	if self.buyLibaoId then 
 		self.buyLibaoId = nil
		DuoBaoActivityController:pullDuoBaoData()
 	end
end

function DuoBaoActivityLiBaoCell:onEnter()
	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end

    self:registerScriptTouchHandler(onTouch)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
end

function DuoBaoActivityLiBaoCell:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end


return DuoBaoActivityLiBaoCell