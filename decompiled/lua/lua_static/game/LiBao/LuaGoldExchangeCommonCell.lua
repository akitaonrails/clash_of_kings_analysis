local LuaGoldExchangeCommonCell = class("LuaGoldExchangeCommonCell",
	function()
        return cc.Layer:create() 
	end
)
LuaGoldExchangeCommonCell.__index = LuaGoldExchangeCommonCell

local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
-- function LuaGoldExchangeCommonCell.getCellSize()
--     return cc.size(640, 70)
-- end

-- showType 2 新月卡展示界面
function LuaGoldExchangeCommonCell:ctor(params,libaoId)
    local  proxy = cc.CCBProxy:create()
    self.showType = params.showType or 0
    self.libaoId = libaoId
    self.m_isNewType = false
    
    self:setScale(1)
    local ccbiUrl
    if self.showType == 0 then
        if params.isNewType then
            self.m_isNewType = true
            ccbiUrl = "ccbi/Lua_LiBaoCommonItemCell.ccbi"
            self.cellSize = LibaoCommonFunc.getNewShowType0Siz()
            self.iconWidth = 100
            self:setScale(0.8)
        else
            ccbiUrl = "ccbi/Lua_LiBaoCommonCell.ccbi"
            self.cellSize = cc.size(640, 70)
            self.iconWidth = 60
        end
    elseif self.showType == 2 then
        ccbiUrl = "ccbi/MonthCardShowItemCell.ccbi"
        self.cellSize = cc.size(490, 80)
        self.iconWidth = 60
    else
        ccbiUrl = "ccbi/Lua_GoldMoreInfoCell.ccbi"
        self.cellSize = cc.size(514, 74)
        self.iconWidth = 60
    end

    local  node  = CCBReaderLoad(ccbiUrl, proxy, self)
    if(nil == node) then
        return
    end
    
    self:addChild(node)
    self.ccbNode = node
    -- self.viewSize = cc.size(640, 70)
    local nodeSize = node:getContentSize()
    self:setContentSize(self.cellSize)
    node:setPosition(cc.p(((self.cellSize.width - nodeSize.width)/2), (self.cellSize.height - nodeSize.height)/2))
    self.nodeSize = nodeSize

    registerTouchHandler(self)
    registerNodeEventHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
	return self
end


function LuaGoldExchangeCommonCell:onExit()
    if self.descNode then
        self.descNode:removeFromParent()
        self.descNode=nil 
    end
end

function LuaGoldExchangeCommonCell:recaleCombineIcon(itemId)
    local combineIconNode = self.m_iconNode:getChildByTag(GOODS_COMBINE_ICON_TAG)
    if combineIconNode then
        local settings = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", itemId, "combine_icon") 
        -- dump(settings, "settings+++"..itemId)
        -- settings = "icon_Wings_9_face,10,-10,0.3"
        local tblSet = string.split(settings,",")
        if #tblSet >= 4 then 
            local scale = 56/96 --礼包图标:56*56  背包图标:96*96
            combineIconNode:setScale(tonumber(tblSet[4])*scale)
            combineIconNode:setPosition(tonumber(tblSet[2])*scale, tonumber(tblSet[3])*scale)
        end
    end
end 

function LuaGoldExchangeCommonCell:refresh(params)
    -- dump(params, "LuaGoldExchangeCommonCell:refresh+++",10)
    self.itemData = params.itemData
    self.parentNode = params.parentNode
    -- LibaoCommonFunc.createItemInfoShow(self.itemData, self.m_iconNode, self.iconWidth, self.m_nameLabel, self.m_numLabel)

    LibaoCommonFunc.createDataItemTouchNode({
        itemData = self.itemData,
        iconNode = self.m_iconNode,
        iconSize = self.iconWidth,
        nameLabel = self.m_nameLabel,
        numLabel = self.m_numLabel,
        touchParentNode = self.parentNode,
        beTouch = true,
        })
    local colorType = nil
    if self.itemData.shine then
        colorType = tonumber(self.itemData.shine)
    end
    if self.itemData and self.itemData.libaoId then 
        self.libaoId = self.itemData.libaoId
    end
    self:recaleCombineIcon(self.itemData.itemId)
    
    if colorType then
        -- dump("LuaGoldExchangeCommonCell:refresh colorType is: " ..colorType)
        local color = CCCommonUtilsForLua:call("getItemColor", colorType)
        if not self.shineNode then
            local img = CCLoadSprite:call("createScale9Sprite", "scale9ColorFrame.png")
            if self.showType == 0 then
                img:setContentSize(cc.size(600, 64))
                img:setPosition(cc.p(320, 40))
            else
                img:setContentSize(cc.size(self.cellSize.width-10, self.cellSize.height))
                img:setPosition(cc.p(self.cellSize.width*0.5, self.cellSize.height*0.5))
            end
            local cbf1 = cc.blendFunc(gl.SRC_ALPHA, gl.ONE) --GL_ONE, can't find
            img:setBlendFunc(cbf1)
            img:setColor(color)
            img:setOpacity(200)
            self:addChild(img)
            self.shineNode = img
        else
            self.shineNode:setColor(color)
        end
        if self.showType == 0 then
            self.shineNode:setVisible(false)
        else 
           self.shineNode:setVisible(true)

        end 
       

        for i = 0, 2 do
            if i ~= 1 then 
                local particle = ParticleController:call("createParticle", "PackageSuperValue_"..i, {0, 0})
                 self.m_iconNode:addChild(particle)
                particle:setContentSize(cc.size(9999, 9999))
            end
        end
    else
        if self.shineNode  then
            self.shineNode:setVisible(false)
        end
    end
    self:showCouponItemCount()
    self:applyLiBaoBgCellLocalization()
end

--对礼包底部列表的cell本地化
function LuaGoldExchangeCommonCell:applyLiBaoBgCellLocalization( )
    -- dump("LuaGoldExchangeCommonCell:applyLiBaoBgLocation+++")
    if not LibaoLocalizationController:isFuntionOpen() then
        dump("jun yu libao bg localiztion is not open2++++")
        return
    end
    local numBg = LibaoLocalizationController:getNumBg(self.libaoId)
    local cellBg = LibaoLocalizationController:getCellBg(self.libaoId)

    if self.showType == 0 then
        -- if cellBg == 'JA_cell.png' then
        --     self.m_nameLabel:setColor(cc.c3b(95,46,26))
        -- end 
    else
        if cellBg ~= 'CN_cell.png' then
            local is_default = cellBg == nil and numBg == nil
            local r,g,b = LibaoLocalizationController:getTxtClr(self.libaoId)
            if not (self.showType == 0 and is_default) and r and g and b then 
                self.m_nameLabel:setColor(cc.c3b(r,g,b))
            end
            local r1,g1,b1 = LibaoLocalizationController:getNumClr(self.libaoId)
            if not (self.showType == 0 and is_default) and r1 and g1 and b1 then 
                self.m_numLabel:setColor(cc.c3b(r1,g1,b1))
            end
            if self.m_spriteCellBg and self.showType ~= 0 then
                self.m_spriteCellBg:setOpacity(100)
            end
        end
    end 
   
    if self.showType == 0 then
        -- ccbiUrl = "ccbi/Lua_LiBaoCommonCell.ccbi"
        if cellBg and self.m_spriteCellBg then 
            self.m_spriteCellBg:setSpriteFrame(CCLoadSprite:call("loadResource", cellBg))
            self.m_spriteCellBg:setOpacity(255)
           self.m_spriteCellBg:setPreferredSize(cc.size(604, 60))
        elseif self.m_spriteCellBg then
            self.m_spriteCellBg:setSpriteFrame(CCLoadSprite:call("loadResource", "Common666_libao_xinxibg.png"))
            self.m_spriteCellBg:setPreferredSize(cc.size(604, 65))
            self.m_spriteCellBg:setPositionY(49)
        end
       -- self.m_spriteCellBg:setPreferredSize(cc.size(604, 60))
        if numBg then
            self.m_NumTextBg:setSpriteFrame(CCLoadSprite:call("loadResource", numBg)) 
        end
        
    elseif self.showType == 2 then
        -- ccbiUrl = "ccbi/MonthCardShowItemCell.ccbi"
        if cellBg and self.m_spriteCellBg then
            self.m_spriteCellBg1:setSpriteFrame(CCLoadSprite:call("loadResource", cellBg))
            self.m_spriteCellBg2:setSpriteFrame(CCLoadSprite:call("loadResource", cellBg))
            self.m_spriteCellBg1:setScaleX(2.8)
            self.m_spriteCellBg1:setScaleY(1.2)
            self.m_spriteCellBg2:setScaleX(2.8)
            self.m_spriteCellBg2:setScaleY(1.2)
        end
    else
        -- ccbiUrl = "ccbi/Lua_GoldMoreInfoCell.ccbi"
        if cellBg and self.m_spriteCellBg then
            self.m_spriteCellBg:setSpriteFrame(CCLoadSprite:call("loadResource", cellBg))
            self.m_spriteCellBg:setPreferredSize(cc.size(463, 60))
        end
        if numBg then
           self.m_spritePriceBg:setSpriteFrame(CCLoadSprite:call("loadResource", numBg))
        end
    end
    self.m_is_default = is_default
end

--显示使用优惠券后实际物品数量
function LuaGoldExchangeCommonCell:showCouponItemCount( )
    -- dump(self.itemData,"LuaGoldExchangeCommonCell:showCouponItemCount+++")
    local hasCouItemCount = false
    if self.itemData.couItemCount then 
        hasCouItemCount = true
        self.m_couNumLabel:setString("X"..self.itemData.couItemCount)    
    end
    self.m_spriteRedLine:setVisible(hasCouItemCount)
    self.m_couNumLabel:setVisible(hasCouItemCount)

    local priceBgY = 0
    local numberLabelY = -5
    local numberLableCol = cc.c3b(254, 253, 203)
    local numberLableNewCol = cc.c3b(204, 165, 73)
    if self.showType == 0 then
        -- ccbiUrl = "ccbi/Lua_LiBaoCommonCell.ccbi"
        -- dump("aaaaaaaaaaaaaaaaaaa1")
        local curLanguage = LocalController:call("getLanguageFileName")
        local OffestY  = 4

        local m_NumTextBgPos =  5
       
        if hasCouItemCount then 
            priceBgY = 10
            numberLabelY = 5
            numberLableCol = numberLableNewCol
        else
            numberLableCol = cc.c3b(255, 227, 131)
            if self.m_is_default then
                numberLabelY = 2
            elseif curLanguage == "ar" then
                numberLabelY = -5
            else
                numberLabelY = 0
            end
            numberLableCol = cc.c3b(255, 227, 131)
        end
        priceBgY = priceBgY + OffestY
        numberLabelY = numberLabelY + OffestY

        if curLanguage == "ar" then 
            self.m_NumTextBg:setPositionY(priceBgY)
            self.m_NumTextBg:setPositionX(m_NumTextBgPos)
            self.m_numLabel:setPositionY(numberLabelY + 6 )
            self.m_numLabel:setColor(numberLableCol)
        else 
            self.m_NumTextBg:setPositionY(priceBgY)
            self.m_NumTextBg:setPositionX(m_NumTextBgPos + 2)
            self.m_numLabel:setPositionY(numberLabelY+1)
            self.m_numLabel:setColor(numberLableCol)
        end 

        if self.m_isNewType then
            self.m_numLabel:setPositionY(12)
        end
       
        local numBg = LibaoLocalizationController:getNumBg(self.libaoId)
        if not numBg then 
            self.m_NumTextBg:setPositionY(2)
        end 
        -- self.m_numLabel:setString('X10,000,000')
    elseif self.showType == 2 then
        -- dump("aaaaaaaaaaaaaaaaaaa2")
        -- ccbiUrl = "ccbi/MonthCardShowItemCell.ccbi"
        numberLabelY = 39
        if hasCouItemCount then 
            numberLabelY = 49
            numberLableCol = numberLableNewCol
        end
        self.m_numLabel:setPositionY(numberLabelY)
        self.m_numLabel:setColor(numberLableCol)
    else
        -- ccbiUrl = "ccbi/Lua_GoldMoreInfoCell.ccbi"
        -- dump("aaaaaaaaaaaaaaaaaaa3")
        priceBgY = 39
        numberLabelY = 34
        if hasCouItemCount then 
            priceBgY = 49
            numberLabelY = 44
            numberLableCol = numberLableNewCol
        end
        self.m_spritePriceBg:setPositionY(priceBgY)
        self.m_numLabel:setPositionY(numberLabelY)
        self.m_numLabel:setColor(numberLableCol)
    end
end

function LuaGoldExchangeCommonCell:addGroupIconParticle()
    for i = 0, 2 do
        local particle = ParticleController:call("createParticle", "PackageSuper_"..i, {0, 0})
        self.m_iconNode:addChild(particle)
        particle:setContentSize(cc.size(9999, 9999))
    end
end

function LuaGoldExchangeCommonCell:onTouchBegan(x, y)
    -- dump(self:isVisible(true), " LuaGoldExchangeCommonCell:onTouchBegan ~~~~~ ")

    self.m_beganPos = cc.p(x, y)
    self.touchMoved = true
    if self:isVisible(true) and touchInside(self.parentNode, x, y) and touchInside(self, x, y) then
        local curView = PopupViewController:call("getCurrentPopupView")
        if curView == nil then
            return false
        end
        local rewardStr = CCCommonUtilsForLua:call("getPropById", self.itemData.itemId, "reward_info")
        self.touchMoved = false
        if rewardStr == "" then
            self.touchX = x
            self.touchY = y
            local name = CCCommonUtilsForLua:getPropById(tostring(self.itemData.itemId), "name")
            local content
            local setColor 
            if self.itemData.type == 0 then
                content = getLang(CCCommonUtilsForLua:getPropById(self.itemData.itemId, "description"))
            else
                content = LibaoCommonFunc.getEquipDescById(self.itemData.itemId)
                local equipInfo = EquipmentController:getEquipDataById(self.itemData.itemId)
                if equipInfo and equipInfo.color then
                    setColor = EquipmentController:getEquipShowColor(tonumber(equipInfo.color))
                end
            end
            local descNode = CommonItemDescNode:call("create", getLang(name), content, false)
            local newPos = curView:convertToNodeSpace(cc.p(x, y))
            curView:addChild(descNode)
            local size = descNode:getContentSize()
            local winSize = curView:getContentSize()
            local x = newPos.x
            local y = newPos.y
            if newPos.x < size.width *0.5+10 then
                newPos.x = size.width *0.5+10
            elseif newPos.x > winSize.width - size.width *0.5-10 then
                newPos.x = winSize.width - size.width *0.5-10
            end
            newPos.y = newPos.y + size.height * 0.5 + 40
            descNode:setPosition(newPos)
            if setColor then
                descNode:call("setContentColor", setColor)
            end
            self.descNode = descNode
        end
        return true
    end

    return false
end

function LuaGoldExchangeCommonCell:onTouchMoved(x, y)
    -- dump(" LuaGoldExchangeCommonCell:onTouchMoved ~~~~~ ")
    if not self.touchMoved and self.touchX and self.touchY and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 200 then
        if self.descNode then
            self.descNode:removeFromParent()
            self.descNode=nil
        end
        self.touchMoved = true
    end
end

function LuaGoldExchangeCommonCell:onTouchEnded(x, y)
    -- dump(" LuaGoldExchangeCommonCell:onTouchEnded ~~~~~ ")
    if self.descNode then
        self.descNode:removeFromParent()
        self.descNode=nil 
    end

    if self.touchMoved == false and ccpSquareDistance(self.m_beganPos, cc.p(x, y)) < 5 then
        LuaController:flyHint("", "", flyStr)
        local rewardStr = CCCommonUtilsForLua:call("getPropById", self.itemData.itemId, "reward_info")
        if rewardStr ~= "" then 
            local rewardVec = string.split(rewardStr, "|")
            local rewardId = rewardVec[1]
            local rwd = GlobalData:call("getCachedRewardData", rewardId)
            local rwdData = arrayToLuaTable(rwd)

            if #rwdData == 0 then
                GlobalData:call("checkAndRequestRewardData", rewardId)
            end
            local titleName
            if #rewardVec < 2 then  
                titleName = getLang("9200246")
            else
                if rewardVec[2] == 0 then 
                    titleName = getLang("9200246")
                else 
                    titleName = getLang("9200247")
                end
            end
            local view = Drequire("commonView.RewardListShowView"):create({rewardId = rewardId, reward = rwdData, btnName = getLang("101274"), titleName = titleName, rewardInfo = rewardVec})
            PopupViewController:addPopupView(view)
        end
    end
end


return LuaGoldExchangeCommonCell