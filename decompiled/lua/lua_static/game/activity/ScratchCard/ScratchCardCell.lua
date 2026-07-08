local ScratchCardCell = class("ScratchCardCell", cc.Layer)

function ScratchCardCell:create(idx)
    local cell = ScratchCardCell.new(idx)
    Drequire("game.activity.ScratchCard.ScratchCardCell_ui"):create(cell, 0)
    if cell:initView(idx) then return cell
    end
end
function ScratchCardCell:initView(idx)
    self.idx = idx - 1
    self.showTotallb = false
    self.itemlbPrefix = "X"
    -- bg
    self.ui.m_maskSp2:setVisible(false)
    local picBgName = idx % 4 == 0 and "57709_guaguale10.png" or "57709_guaguale09.png" 
    local picBgFrame = CCLoadSprite:call("getSF", picBgName)
    if picBgFrame then
        self.ui.m_maskSp:setSpriteFrame(picBgFrame)
    end
    
    self:updTc()
    
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
            -- self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
    
    return true
end

function ScratchCardCell:updTc()
    self.isOpenScratchTc = CCCommonUtilsForLua:isFunOpenByKey("scrape_happy_tc")
    if not self.isOpenScratchTc then
        self.ui.m_tc:setVisible(false)
    else
        -- self:initTcMask()--
	end
end

function ScratchCardCell:refreshCell(data, itemId, batchScrape, selectCb)
    self.ui.m_aniKuangNode:removeAllChildren()
    -- dump(data, "ScratchCardCell:refreshCell data")
    self.cardData = data
    -- if table.isNilOrEmpty(data) then return end
    self.isScrape = data.isScrape == "1"
    self.itemId = itemId
    self.selectCb = selectCb

    self.showScrapeTc = data.isScrape == "0" and tonumber(data.multiple) > 1
    self:updTc()
    
    local index = self.idx + 1
    local isManual = function()
        if not string.isNilOrEmpty(batchScrape) and batchScrape == "1" and not self.isScrape then
            return true
        else 
            return false
        end
    end
    
    self.ui.m_maskSp:setVisible(not self.isScrape or isManual())
    self.ui.m_manualBg:setVisible(isManual())
    if self.isOpenScratchTc then 
        self.ui.m_maskSp:setVisible(false)
        self.ui.m_manualBg:setVisible(false)
    end
    local showState = self.isScrape or isManual()
    self.ui.m_itemNode:setVisible(showState)
    self.ui.m_picBG1:setVisible(showState)
    local showMulAni = self.isScrape == true or isManual() 
    self.isNumber = false
    local picName = "57709_guaguale06.png"
    local picNamekuang = "57709_guaguale05.png"
    if data.type == "1" and index%4 ~= 0 and showMulAni then
        picName = "57709_guagualeshuzi"..data.multiple..".png"
        picNamekuang = "57709_guaguale02.png"
        local atlasfile = "sk_guaguale_zhongji.atlas"
        local jsonfile = "guaguale_tx_zhongji.json"
        local anim = utils.createSpineAnimation(atlasfile, jsonfile)
        if anim then
            self.ui.m_aniKuangNode:addChild(anim)
            anim:setAnimation(0, "animation", true)
        end
        self.isNumber = true
    end
    if data.type == "2" and showMulAni then 
        picName = "57709_guaguale11.png"
        picNamekuang = "57709_guaguale04.png"
        local atlasfile = "sk_guaguale_gaoji.atlas"
        local jsonfile = "guaguale_tx_gaoji.json"
        local anim = utils.createSpineAnimation(atlasfile, jsonfile)
        if anim then
            self.ui.m_aniKuangNode:addChild(anim)
            anim:setAnimation(0, "animation", true)
        end
    end
   
    if index % 4 == 0 then 
        picName = CCCommonUtilsForLua:getPropByIdGroup("goods", self.itemId, "icon") .. ".png"
        self.ui.m_multipleBg:setVisible(self.isScrape)
        self.ui.m_lbMultiple:setVisible(self.isScrape)
        -- self.ui.m_lbMultiple:setString("X"..data.multiple)
        if not self.showTotallb then
            if tonumber(data.multiple) > 1 then 
                self.ui.m_lbMultiple:setString(self.itemlbPrefix..data.multiple)
            else
                self.ui.m_lbMultiple:setString("")
            end
        end
    end
    local frame = CCLoadSprite:call("createSprite", picName)
    CCCommonUtilsForLua:call("setSpriteMaxSize", frame, 90, true)
    local kuang = CCLoadSprite:call("createSprite", picNamekuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", frame, 90, true)
    self.ui.m_itemNode:removeAllChildren()
    self.ui.m_itemNode:addChild(kuang)
    if data.type == "2" then
        local picNameBg = "57709_guaguale03.png"
        local frameBg = CCLoadSprite:call("createSprite", picNameBg)
        CCCommonUtilsForLua:call("setSpriteMaxSize", frame, 90, true)
        self.ui.m_itemNode:addChild(frameBg)
    end
    local mulShow = self.isOpenScratchTc and showState or self.isScrape
    frame:setVisible(mulShow)
    self.ui.m_itemNode:addChild(frame)
end

-- 单刮动画
function ScratchCardCell:playScrape(callback)
    local atlasfile = "sk_guaguale_tx_1guakai.atlas"
    local jsonfile = "guaguale_tx_1guakai.json"
    local anim = utils.createSpineAnimation(atlasfile, jsonfile)
    local animtime = 0
    if anim then
        self.ui.m_aniNode:removeAllChildren()
        self.ui.m_aniNode:addChild(anim)
        anim:setAnimation(0, "animation", false)
        if animtime == 0 then 
            animtime = anim:call("getAnimationDuration", "animation")
        end
        anim:runAction(utils.getDelayAction(animtime, function (  )
            anim:removeFromParent()
        end))
    end

    if callback then
        callback()
    end
end

function ScratchCardCell:getScrape()
    return self.isScrape or false
end

function ScratchCardCell:onTouchBegan(x, y)
    if self.isScrape then 
        return 
    end
    if isTouchInside(self.ui.m_touchNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function ScratchCardCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x ,y)) > 10 then return end
    CCSafeNotificationCenter:postNotification("ScratchCard.Select", CCInteger:create(atoi(self.idx)))
end

function ScratchCardCell:checkIsInside(x, y)
    if isTouchInside(self.ui.m_touchNode, x, y) then
        return true
    end
    return false
end

function ScratchCardCell:updatelbMul(multi, isSlowUp)
    local count = multi * self.cardData.multiple
    self.showTotallb = true
    if isSlowUp then
        local t_inc = utils.attachSlowIncForLabelPre(self.ui.m_lbMultiple,self, 1, 0, self.itemlbPrefix, self.cardData.multiple)
        t_inc:setString(tostring(count))
    else
        self.ui.m_lbMultiple:setString(self.itemlbPrefix..count)
    end
end

return ScratchCardCell