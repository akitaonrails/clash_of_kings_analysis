local FlopCardShowView = class("FlopCardShowView", function()
    return PopupBaseView:create()
end
)
FlopCardShowView.__index = FlopCardShowView

------------------------------------------ FlopCardShowView Start --------------------------------------------
function FlopCardShowView:create(tbl)
	local view = FlopCardShowView.new()
    Drequire("game.activity.festivalFlopCard.FlopCardShowView_ui"):create(view, 0)
	if view:initView(tbl) == false then
		return nil
	end
  	return view
end

function FlopCardShowView:initView(tbl)
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.ui.m_titleTTF:setString(getLang("9200644"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_shareBtn, getLang("101274"))

    self.m_flopCardInfo = tbl
    self:refreshData()
    return true
end

function FlopCardShowView:onEnter()
    -- dump("FlopCardShowView:onEnter")
end

function FlopCardShowView:onExit()
    -- dump("FlopCardShowView:onExit")

end

function FlopCardShowView:refreshData(  )
	for i=1, 9 do
		local cardNode1 = self.ui.m_aniList:getChildByTag(i - 1)
		local goodsNode1 = cardNode1:getChildByTag(1)
		local icon = goodsNode1:getChildByTag(1)
        local bgIcon = goodsNode1:getChildByTag(3) 
        local yesNode = cardNode1:getChildByTag(10)
        local rateBg = cardNode1:getChildByTag(11)
        local rateTxt = cardNode1:getChildByTag(9) 
		local multyIcon = cardNode1:getChildByTag(8)
		local multyBg = cardNode1:getChildByTag(7)
        local isGoods = false
		if tonumber(self.m_flopCardInfo.lotteryInfo[i].goodsId) > 0 and tonumber(self.m_flopCardInfo.lotteryInfo[i].goodsId) <= 100 then
            multyIcon:setVisible(true)
            multyBg:setVisible(true)
            goodsNode1:setVisible(false)
            multyIcon:setString("x" .. self.m_flopCardInfo.lotteryInfo[i].goodsId)
            isGoods = true
        else
        	multyIcon:setVisible(false)
            multyBg:setVisible(false)
            goodsNode1:setVisible(true)
			
			local pic = CCCommonUtilsForLua:call("getIcon", self.m_flopCardInfo.lotteryInfo[i].goodsId)
			icon:setSpriteFrame(CCLoadSprite:call("loadResource", pic))
			
			local color = math.tonumber(CCCommonUtilsForLua:call("getPropById", self.m_flopCardInfo.lotteryInfo[i].goodsId, "color"))
		    local bgPicName = CCCommonUtilsForLua:call("getToolBgByColor", color)
		    bgIcon:setSpriteFrame(CCLoadSprite:call("loadResource", bgPicName))
			    
			local txt = goodsNode1:getChildByTag(2)
            txt:setString(self.m_flopCardInfo.lotteryInfo[i].goodsNum)
		end

        if tonumber(self.m_flopCardInfo.lotteryInfo[i].posState) > 0 then 
            yesNode:setVisible(true)
            rateBg:setVisible(false)
            rateTxt:setVisible(false)
            if isGoods then
                CCCommonUtilsForLua:call("setSpriteGray", multyBg, true)
            else
                CCCommonUtilsForLua:call("setSpriteGray", icon, true)
                CCCommonUtilsForLua:call("setSpriteGray", bgIcon, true)
            end
        else
            yesNode:setVisible(false)
            rateBg:setVisible(true)
            rateTxt:setVisible(true)
            rateTxt:setString(self.m_flopCardInfo.lotteryInfo[i].showRate .. "%")
        end

		local diamenNode = cardNode1:getChildByTag(2)
		local diamenIcon = diamenNode:getChildByTag(0)
		local picName = "Lottery_rating" .. self.m_flopCardInfo.cardType .. ".png"
		diamenIcon:setSpriteFrame(CCLoadSprite:call("loadResource", picName))

		local parNode = cardNode1:getChildByTag(6)
		parNode:removeAllChildren()
		if tonumber(self.m_flopCardInfo.lotteryInfo[i].isHighLight) == 1 then 
			self:createCardParticle(parNode)
		end
		
	end
end

function FlopCardShowView:onTouchBegan(x, y)
	if not touchInside(self.ui.m_bg, x, y) then
		self:call("closeSelf")
	end

    for i=0,8 do
        local touchNode = self.ui.m_aniList:getChildByTag(i):getChildByTag(3)
        local newPos = self:convertToNodeSpace(cc.p(x, y))
        if touchInside(touchNode, x, y) then
            print("cjy touchindex ", i)
            self.touchPosX = x
            self.touchPosY = y
            self.ui.m_desNode:setVisible(true)
            self.ui.m_desNode:setPosition(cc.p(x, y))
            if CCCommonUtilsForLua:isIosAndroidPad() then
                self.ui.m_desNode:setPosition(cc.p(x / 2.4, y / 2.4))
            end
            local goodsId = self.m_flopCardInfo.lotteryInfo[i + 1].goodsId
            if tonumber(goodsId) > 0 and tonumber(goodsId) < 100 then
                self.ui.m_desName:setString(getLang("9200657"))
                self.ui.m_desLabel:setString(getLang("9200658"))
            elseif self:checkBeEquipment(goodsId) then
                local dialog = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", goodsId, "name")
                name = getLang(dialog)
                desc = LibaoCommonFunc.getEquipDescById(goodsId)
                self.ui.m_desName:setString(name)
                self.ui.m_desLabel:setString(desc)
            else
                local name = CCCommonUtilsForLua:call("getNameById", tostring(goodsId))
                local desc = CCCommonUtilsForLua:call("getPropById", tostring(goodsId), "description")
                self.ui.m_desName:setString(name)
                self.ui.m_desLabel:setString(getLang(desc))
            end
            break
        end
    end
    return true
end

function FlopCardShowView:onTouchMoved(x, y)
    if ccpSquareDistance(cc.p(self.touchPosX, self.touchPosY), cc.p(x, y)) > 200 then
        self.ui.m_desNode:setVisible(false)
    end
end

function FlopCardShowView:onTouchEnded(x, y)
    self.ui.m_desNode:setVisible(false)
end

function FlopCardShowView:checkBeEquipment( lo_id )
    local all_info = self.m_flopCardInfo
    if not table.isNilOrEmpty(all_info.equip_array) then
        local findInfo = table.find(all_info.equip_array,function ( cur )
            return cur.value.itemId == lo_id
        end)

        return not not findInfo
    end
    return CCCommonUtilsForLua:isEquip(lo_id)
end

function FlopCardShowView:createCardParticle( goodsNode1 )
	local resName = "UIGlow_UD_1"
    local particle = ParticleController:call("createParticle", resName)
    particle:setPosition(cc.p(0, 90))
    particle:setContentSize(cc.size(9999, 9999))
    goodsNode1:addChild(particle)

	resName = "UIGlow_UD_1"
    local particle2 = ParticleController:call("createParticle", resName)
    particle2:setPosition(cc.p(0, -90))
    particle2:setContentSize(cc.size(9999, 9999))
    goodsNode1:addChild(particle2)

	resName = "UIGlow_UD_2"
    local particle3 = ParticleController:call("createParticle", resName)
    particle3:setPosition(cc.p(0, 0))
    particle3:setContentSize(cc.size(9999, 9999))
    goodsNode1:addChild(particle3)

	resName = "UIGlow_LR_1"
    local particle4 = ParticleController:call("createParticle", resName)
    particle4:setPosition(cc.p(90, 0))
    particle4:setContentSize(cc.size(9999, 9999))
    goodsNode1:addChild(particle4)

	resName = "UIGlow_LR_1"
    local particle5 = ParticleController:call("createParticle", resName)
    particle5:setPosition(cc.p(-90, 0))
    particle5:setContentSize(cc.size(9999, 9999))
    goodsNode1:addChild(particle5)

	resName = "UIGlow_LR_2"
    local particle6 = ParticleController:call("createParticle", resName)
    particle6:setPosition(cc.p(0, 0))
    particle6:setContentSize(cc.size(9999, 9999))
    goodsNode1:addChild(particle6)

	resName = "UIGlow_LR_3"
    local particle7 = ParticleController:call("createParticle", resName)
    particle7:setPosition(cc.p(0, 0))
    particle7:setContentSize(cc.size(9999, 9999))
    goodsNode1:addChild(particle7)

end

function FlopCardShowView:onShareBtnClick(  )
	self:call("closeSelf")
end
return FlopCardShowView
