
local AlchemyWorkShopIllustratedCell = class("AlchemyWorkShopIllustratedCell", cc.TableViewCell)
local AwsCtl = require("game.workShop.Alchemy2024.AlchemyWorkShopCtl"):getInstance()

function AlchemyWorkShopIllustratedCell:create()
	local view = AlchemyWorkShopIllustratedCell.new()
    Drequire("game.workShop.Alchemy2024.AlchemyWorkShopIllustratedCell_ui"):create(view)
    view:initView()
	return view
end

function AlchemyWorkShopIllustratedCell:initView()
	local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        	return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)
end

function AlchemyWorkShopIllustratedCell:refreshCell(info, idx)
    -- dump(info, "AlchemyWorkShopIllustratedCell", 10)
    self.m_info = info
    self.m_parentIns = info.parentIns
    self.isSelected = info.isSelected
    self.selectType = info.selectType
    self.m_idx = idx
    self.ui.m_icon:removeAllChildren()
    self.ui.m_selectedBg:setVisible(false)
    self.ui.m_selectedBg:setVisible(self.isSelected)
    self.ui.m_iconLock:setVisible(info.state == "0")
    local itemNum = tonumber(info.num) or 0
    self.ui.m_numLabel:setVisible(itemNum >= 0)
    self.ui.m_numBg:setVisible(itemNum >= 0)
    self.ui.m_nameLabel:setVisible(info.showNameLb)
    if info.itemType == 1 then -- 配方
        AwsCtl:setFormulaNode(self.ui.m_icon, info.formulaId, self.ui.m_numLabel, info.num, self.ui.m_bgQuality)
    else 
        local curNum = 0
        local itemInfo = {
            type = "7",
            value = {
                id = info.itemId,
                num = itemNum,
            },
            -- txtBg = atoi(info.num) > 0
        }
        local nameLb = info.showNameLb and self.ui.m_nameLabel or nil
        LibaoCommonFunc.createRewardItemInfo(itemInfo, self.ui.m_icon, 90, nameLb, self.ui.m_numLabel, nil, info.showDetail==true)
        self.ui.m_numLabel:setString(CC_ITOA_K(atoi(info.num)))
        curNum = utils.getItemNum(info.itemId)
        if info.showOwnNum == 1 then
            self.ui.m_perText1:setVisible(true)
            self.ui.m_perText1:setString(CC_ITOA_K(curNum).."/")
            self.ui.m_perText1:setPositionX(self.ui.m_numLabel:getPositionX()-self.ui.m_numLabel:getContentSize().width)
            if curNum >= atoi(info.num) then
                self.ui.m_perText1:setColor(cc.c3b(0, 255, 0))
            else
                self.ui.m_perText1:setColor(cc.c3b(255, 0, 0))
            end
        end
        if info.isGray ~= nil then
            self:setGray(self.ui.m_icon, info.isGray)
        end
    end
end

function AlchemyWorkShopIllustratedCell:setGray(node,state)
    local spritebg = node:getChildByTag(GOODS_BG_TAG)
    local spriteicon = node:getChildByTag(GOODS_ICON_TAG)
    if spritebg then
        CCCommonUtilsForLua:call("setSpriteGray", spritebg, state)
    end
    if spriteicon then
        CCCommonUtilsForLua:call("setSpriteGray", spriteicon, state)
    end
end

function AlchemyWorkShopIllustratedCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if isTouchInside(self.ui.m_touchLayer, x, y) then
        return true
    end
    return false
end

function AlchemyWorkShopIllustratedCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function AlchemyWorkShopIllustratedCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end
    
    if not self.isSelected and self.m_parentIns then
        local curView = PopupViewController:call("getCurrentPopupView")
        if curView then
            curView:removeChildByName('pop_descNode')
        end
        self.m_parentIns:setSelectedIndex(self.m_idx+1, self.selectType)    
    end
end

return AlchemyWorkShopIllustratedCell
