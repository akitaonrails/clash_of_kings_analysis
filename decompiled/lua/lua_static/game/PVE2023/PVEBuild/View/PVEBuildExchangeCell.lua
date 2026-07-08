
local PVEBuildExchangeCell = class("PVEBuildExchangeCell", cc.TableViewCell)
local EquipQuery = PveEquipmentMgr.getInstance():getEquipQuery()
local ITEM_ICON_SIZE = 90

function PVEBuildExchangeCell:create()
	local view = PVEBuildExchangeCell.new()
    Drequire("game.PVE2023.PVEBuild.View.PVEBuildExchangeCell_ui"):create(view)
    view:initView()
	return view
end

function PVEBuildExchangeCell:initView()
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

function PVEBuildExchangeCell:refreshCell(info, idx)
    self.m_info = info
    local data = info.data
    self.m_parentIns = info.parentIns
    self.isSelected = info.isSelected
    self.m_idx = idx
    self.ui.m_itemNode:removeAllChildren()
    self.ui.m_selectBaseNode:setVisible(false)
    self.ui.m_selectBaseNode:setVisible(self.isSelected or info.isGet)
    self.ui.m_getNode:setVisible(false)
    if info.showGet then
        self.ui.m_selectBaseNode:setVisible(false)
        self.ui.m_getNode:setVisible(true)
    end
    self.ui.m_selectBaseNode:setPositionY(90)
    self.canSelect = info.canSelect == 1
    self.ui.m_perText1:setVisible(false)
    self.ui.m_textBg:setVisible(false)
    local curNum = 0
    if data.type == 5 then
        local nodeEuqip = cc.Node:create()
        local icong_bg = utils.getSafeSprite("icon_kuang.png","icon_kuang.png")
        local icong_bg_size = icong_bg:getContentSize()
        nodeEuqip:addChild(icong_bg)
        local i_scale = (ITEM_ICON_SIZE + 15) / icong_bg_size.width
        icong_bg:setScale(i_scale)

        local nodeItem = cc.Node:create()
		local equipData = EquipQuery:getXmlEuipDataById(data.itemId)
        local infoValue = nil
        if equipData and not string.isNilOrEmpty(equipData.random_attribute) then
            infoValue = {
                extraProperty = equipData.random_attribute,
                extraDialogId = "52631511"
            }
        end
        LibaoCommonFunc.createItemInfoShow(data, nodeItem, ITEM_ICON_SIZE, nil, nil, nil, info.showDetail==true, nil, nil, infoValue)
        self.ui.m_perText:setString(CC_ITOA_K(atoi(data.num)))
        self.ui.m_perText:setVisible(atoi(data.num) > 0)
        self.ui.m_perText:setPositionX(100)
        nodeEuqip:addChild(nodeItem)
        self.ui.m_itemNode:addChild(nodeEuqip)
        curNum = EquipQuery:getEquipNumById(tostring(data.itemId), true)
        self.ui.m_textBg:setVisible(atoi(data.num) > 0)
    elseif data.type == 0 then
        local itemInfo = {
            type = "7",
            value = {
                id = data.itemId,
                num = atoi(data.num) or 1,
            },
            txtBg = atoi(data.num) > 0
        }
        
        LibaoCommonFunc.createRewardItemInfo(itemInfo, self.ui.m_itemNode, 90, nil, self.ui.m_perText, nil, info.showDetail==true)
        self.ui.m_perText:setString(CC_ITOA_K(atoi(data.num)))
        self.ui.m_perText:setVisible(atoi(data.num) > 0)
        curNum = utils.getItemNum(data.itemId)
    end

    if info.showOwnNum == 1 then
        self.ui.m_perText1:setVisible(true)
        self.ui.m_perText1:setString(CC_ITOA_K(curNum).."/")
        self.ui.m_perText1:setPositionX(self.ui.m_perText:getPositionX()-self.ui.m_perText:getContentSize().width)
        if curNum >= atoi(data.num) then
            self.ui.m_perText1:setColor(cc.c3b(0, 255, 0))
        else
            self.ui.m_perText1:setColor(cc.c3b(255, 0, 0))
        end
    end
end

function PVEBuildExchangeCell:onClickSelect()
    if not self.isSelected then
        self.m_parentIns:setSelectedIndex(self.m_idx+1)
    end
end

function PVEBuildExchangeCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if isTouchInside(self.ui.m_picBG1, x, y) then
        return true
    end
    return false
end

function PVEBuildExchangeCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function PVEBuildExchangeCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end
    
    if self.canSelect and not self.isSelected and self.m_parentIns then
        local curView = PopupViewController:call("getCurrentPopupView")
        if curView then
            curView:removeChildByName('pop_descNode')
        end
        self.m_parentIns:setSelectedIndex(self.m_idx+1)
    end
end

return PVEBuildExchangeCell
