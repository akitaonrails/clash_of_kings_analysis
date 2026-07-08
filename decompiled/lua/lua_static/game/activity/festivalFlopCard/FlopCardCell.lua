local FlopCardCell = class("FlopCardCell", function()
    return cc.Layer:create()
end)

ccb["FlopCardCell"] = ccb["FlopCardCell"] or {}
local FestivalFlopCardController = require("game.activity.festivalFlopCard.FestivalFlopCardController")
local FLOP_CARD_CELL_TOUCHED = "flopcard_cell_touched"
local CELL_FLOP_FINISH = "cell_flop_finish"

local callFromRefresh = "REFRESH"
local callFromDraw = "DRAW"

local particleTable = 
{
    {name = "UIGlow_UD_1", pos = cc.p(0, 90), zOrder = 1},
    {name = "UIGlow_UD_1", pos = cc.p(0, -90), zOrder = 1},
    {name = "UIGlow_UD_2", pos = cc.p(0, 0), zOrder = 1},
    {name = "UIGlow_LR_1", pos = cc.p(90, 0), zOrder = 1},
    {name = "UIGlow_LR_1", pos = cc.p(-90, 0), zOrder = 1},
    {name = "UIGlow_LR_2", pos = cc.p(0, 0), zOrder = 1},
    {name = "UIGlow_LR_3", pos = cc.p(0, 0), zOrder = 1},
}
local status_preview = 1
local status_cell_floped = 2
local status_cell_not_floped = 3

function FlopCardCell:create(info, idx)
    -- dump(FestivalFlopCardController, "FlopCardCell:create+++++++")
    local ret = FlopCardCell.new()
    Drequire("game.activity.festivalFlopCard.FlopCardCell_ui"):create(ret, 0)
    ret.m_idx = idx
    ret.m_flopCardInfo = info
    ret.m_info = ret.m_flopCardInfo.lotteryInfo[ret.m_idx]

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return ret:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return ret:onTouchMoved(x, y)  
        else  
            return ret:onTouchEnded(x, y)  
        end
    end
    ret:setTouchEnabled(true)
    ret:registerScriptTouchHandler(onTouch)
    ret:setSwallowsTouches(false)
    ret:changeCardsPatterns(status_cell_not_floped)
    local spr = CCLoadSprite:call("getSF", "Lottery_Card_New_Bg.png")
    if spr then 
        ret.ui.m_sprFlopedBg:setSpriteFrame(spr)
    end
    return ret
end

function FlopCardCell:refreshCell()
	self.ui.m_itemNode:setVisible(false)
    local cardNode1 = self.ui.m_itemNode
    local isNoOneFloped = FestivalFlopCardController:isNoOneFloped()
    local isFlopStared = FestivalFlopCardController:getFlopStared()
    local curStatus = status_cell_not_floped
    -- 显示牌面
    if (self.m_info ~= nil and self.m_idx ~= nil and self.m_flopCardInfo ~= nil and tonumber(self.m_info.posState) > 0) 
        or (isNoOneFloped and not isFlopStared) then
    	self.ui.m_lightBg:setVisible(false)
    	self.ui.m_itemNode:setVisible(true)
        if (isNoOneFloped and not isFlopStared) then  --是预览状态
             curStatus = status_preview

        else
             curStatus = status_cell_floped
        end

        local goodsNode1 = cardNode1:getChildByTag(1)
        if tonumber(self.m_info.goodsId) > 0 and tonumber(self.m_info.goodsId) <= 100 then
            self.ui.m_pLabelBMFont3:setVisible(true)
            self.ui.img_multyBg:setVisible(true)
            goodsNode1:setVisible(false)
            self.ui.m_pLabelBMFont3:setString("x" .. self.m_info.goodsId)


        else
            self.ui.m_pLabelBMFont3:setVisible(false)
            self.ui.img_multyBg:setVisible(false)
            goodsNode1:setVisible(true)
            local icon = goodsNode1:getChildByTag(1)
            local pic = CCCommonUtilsForLua:call("getIcon", self.m_info.goodsId)
            icon:setSpriteFrame(CCLoadSprite:call("loadResource", pic))

            local bgIcon = goodsNode1:getChildByTag(3) 
            local color = math.tonumber(CCCommonUtilsForLua:call("getPropById", self.m_info.goodsId, "color"))
            local bgPicName = CCCommonUtilsForLua:call("getToolBgByColor", color)
            bgIcon:setSpriteFrame(CCLoadSprite:call("loadResource", bgPicName))

            local txt = goodsNode1:getChildByTag(2)
            txt:setString(self.m_info.goodsNum)

        end
        self.ui.m_sprGou:setVisible(curStatus ~= status_preview)
		
		local parNode = cardNode1:getChildByTag(4)
		parNode:removeAllChildren()
		if tonumber(self.m_info.isHighLight) == 1 then 
			self:createCardParticle(parNode)
		end
    end
    self:changeCardsPatterns(curStatus)
end

function FlopCardCell:changeCardsPatterns( curStatus )
    -- dump(curStatus,"FlopCardCell:changeCardsPatterns+++")
    -- self.m_flopCardInfo.cardType = 3
    local lotteryCard = "Lottery_Card_" .. self.m_flopCardInfo.cardType .. ".png"
    local spr2 = CCLoadSprite:call("getSF", lotteryCard)
    if spr2 then 
        if curStatus == status_cell_floped or curStatus == status_preview then 
            self.ui.m_lotteryRatingSp:setVisible(true)
            self.ui.m_lotteryRatingSp:setSpriteFrame(CCLoadSprite:call("loadResource", "Lottery_Card_Diamond.png"))
        elseif curStatus == status_cell_not_floped then 
            self.ui.m_lotteryRatingSp:setVisible(false)
        end
        self.ui.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", lotteryCard))
    else
        local picName = "Lottery_rating" .. self.m_flopCardInfo.cardType .. ".png"
        self.ui.m_lotteryRatingSp:setSpriteFrame(CCLoadSprite:call("loadResource", picName))
    end
end

function FlopCardCell:onEnter(  )
	self.am = ccb["FlopCardCell"]["mAnimationManager"]
    self.am:runAnimationsForSequenceNamed("2")  
    self:refreshCell()
end

function FlopCardCell:runFlopAnim( nowPos , tbl)
	self.am:runAnimationsForSequenceNamed("1")	
    local function callback()
        self:animCallBack()
    end
    self.am:setAnimationCompletedCallback(callback)
    self.m_flopCardInfo = tbl
    self.m_info = tbl.lotteryInfo[nowPos]
end

--点击充值按钮
function FlopCardCell:goToLibao()
    LiBaoController.getInstance():showLiBaoView("showGoldBuyPanel")
end

function FlopCardCell:animCallBack(  )
    self:refreshCell()
    CCSafeNotificationCenter:postNotification(CELL_FLOP_FINISH)
end

function FlopCardCell:onExit(  )
    
end

function FlopCardCell:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_touchNode, x, y) and not self.ui.m_itemNode:isVisible() then
        self.m_flopCardInfo = FestivalFlopCardController.m_flopCardInfo
        if tonumber(self.m_flopCardInfo.drawCost) > tonumber(self.m_flopCardInfo.coinNum) then
            if FestivalFlopCardController:isActOver() then 
               local tip = getLang("9200699")     --9200699=您的幸运币不足
               YesNoDialog:call("show", tip)
               return true
            else 
                local function fun(  )
                    if FestivalFlopCardController:isActOver() then 
                        return
                    end
                    self:goToLibao()
                end
                local tip = getLang("9200649")  --9200649=您的幸运币不足，购买礼包可额外获赠幸运币
                YesNoDialog:call("show", tip, cc.CallFunc:create(fun))
            end
            return true
        end

        local saveTime = cc.UserDefault:getInstance():getStringForKey("FLOPCARD_DRAW_TIPS_SHOW", "")
        if saveTime ~= "" then
            saveTime = tonumber(saveTime)
            local curTime = getWorldTime()
            if curTime < saveTime then
                local dict = CCDictionary:create() 
                dict:setObject(CCString:create(self.m_idx), 'idx')
                CCSafeNotificationCenter:postNotification(FLOP_CARD_CELL_TOUCHED, dict)
                return true
            end
        end
        local view = Drequire("game.activity.festivalFlopCard.FlopYesNoDialog"):create(self.m_flopCardInfo.drawCost, self.m_idx, callFromDraw)
        PopupViewController:addPopupView(view)
    end

    ----触摸item  需要有提示
    if  CCCommonUtilsForLua:isFunOpenByKey("flop_card_new") and  isTouchInside(self.ui.m_touchNode, x, y) and self.ui.m_itemNode:isVisible(true) then
        self.touchPosX = x
        self.touchPosY = y
        local goodsId = self.m_info.goodsId
        local name = ""
        local content = ""
        if tonumber(goodsId) > 0 and tonumber(goodsId) < 100 then
            name = getLang("9200657")
            content = getLang("9200658")
        elseif self:checkBeEquipment() then
            local dialog = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", goodsId, "name")
            name = getLang(dialog)
            content = LibaoCommonFunc.getEquipDescById(goodsId)
        else
            name = CCCommonUtilsForLua:call("getNameById", tostring(goodsId))
            content = getLang(CCCommonUtilsForLua:call("getPropById", tostring(goodsId), "description")  )          
        end
        if not self.descNode then
            local curView = PopupViewController:call("getCurrentPopupView")
            self.descNode = CommonItemDescNode:call("create", name, content, false)
            curView:addChild(self.descNode)
        end
        self.descNode:setVisible(true)
        self.descNode:setPosition(cc.p(x, y))
    end

    return true
end

function FlopCardCell:checkBeEquipment(  )
    local all_info = self.m_flopCardInfo
    local lo_id = self.m_info.goodsId
    if not table.isNilOrEmpty(all_info.equip_array) then
        local findInfo = table.find(all_info.equip_array,function ( cur )
            return cur.value.itemId == lo_id
        end)

        return not not findInfo
    end
    return CCCommonUtilsForLua:isEquip(lo_id)
end

function FlopCardCell:onTouchMoved(x, y)
     if  CCCommonUtilsForLua:isFunOpenByKey("flop_card_new") and self.descNode and 
        ccpSquareDistance(cc.p(self.touchPosX, self.touchPosY), cc.p(x, y)) > 200 then
        self.descNode:setVisible(false)
    end


end

function FlopCardCell:onTouchEnded(x, y)
    if   CCCommonUtilsForLua:isFunOpenByKey("flop_card_new") and self.descNode then
         self.descNode:setVisible(false)
    end
     
end

function FlopCardCell:createCardParticle( goodsNode1 )
    for i=1,6 do
        local t = particleTable[i]
        local particle = ParticleController:call("createParticle", t.name)
        particle:setPosition(t.pos)
        goodsNode1:addChild(particle)
    end
end

return FlopCardCell
