
local OptionalWeekCardBoxPrefab = class("OptionalWeekCardBoxPrefab", cc.Node)
function OptionalWeekCardBoxPrefab:ctor(nIdx)
    self.m_nIdx = nIdx
    self:setContentSize(150, 130)
    self:setAnchorPoint(0.5, 0.5)
    utils.getExtendClass( "Template_ui" ):create(self,"OptionalWeekCardBoxPrefab.ccbi",0,nil,true,{'onBtnChoose'})   
    self:initPrefab()
end

function OptionalWeekCardBoxPrefab:initPrefab()
    self.ui.m_pbg1:setVisible(self.m_nIdx <= 3)
    self.ui.m_pbg2:setVisible(self.m_nIdx == 4)
    self.ui.m_pbg3:setVisible(self.m_nIdx == 5)
    self.ui.m_pBulling:setVisible(false)
    self.ui.m_pBullingbg:setVisible(false)
    self.ui.m_pAdd:setVisible(false)
    self.ui.m_plocked:setVisible(false)
    self.ui.m_pNode:removeAllChildren()
end

function OptionalWeekCardBoxPrefab:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.OptionalWeeklyCard.OptionalWeeklyCardMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function OptionalWeekCardBoxPrefab:refreshItem()
    local _ntype = 1
    if self.m_nIdx == 4 then
        _ntype = 2        
    end

    if self.m_nIdx == 5 then
        _ntype = 3        
    end

    self:resetBox()

    local nIdx = nil
    if self.m_nIdx <= 3 then
        local _localItemArry = self:getMgrIns():getLocalBoxData(_ntype)     
        if table.isNilOrEmpty(_localItemArry) then
            return 
        end   
        nIdx = _localItemArry[self.m_nIdx]        
    else
        nIdx = self:getMgrIns():getLocalBoxData(_ntype) 
    end
    
    if nIdx == nil then
        return 
    end


    local curLibaoIndex = self:getMgrIns():getCurrBuyLibaoIndex()
    if curLibaoIndex == 1 then
        if _ntype == 2 or _ntype == 3 then
            return 
        end 
    end

    if curLibaoIndex == 2 then
        if _ntype == 3 then
            return 
        end 
    end

    local _OptionalArray = self:getMgrIns():getOptionalItemArry(_ntype)
    if _OptionalArray[nIdx] then
        local info = _OptionalArray[nIdx]
        local goods_icon = utils.makeGoodsIcon(info.itemId, info.itemNum,nil,{"icon_kuang.png",
        55,1,{cc.c3b(255, 255, 255),20} })
        goods_icon.m_icong_bg:setVisible(false)
        goods_icon.m_sprNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
        self.ui.m_pNode:removeAllChildren()
        self.ui.m_pNode:addChild(goods_icon)
        self.ui.m_pBulling:setVisible(true)
        self.ui.m_pBullingbg:setVisible(true)
        
        self.ui.m_pAdd:setVisible(false)
    end
end


function OptionalWeekCardBoxPrefab:resetBox()    
    self.ui.m_plocked:setVisible(false)
    local curLibaoIndex = self:getMgrIns():getCurrBuyLibaoIndex()
    if curLibaoIndex == 1 then
        if self.m_nIdx == 4 or self.m_nIdx == 5 then
            self.ui.m_plocked:setVisible(true)
        end
    end

    if curLibaoIndex == 2 and self.m_nIdx == 5 then
        self.ui.m_plocked:setVisible(true)
    end

    self.ui.m_pBulling:setVisible(false)
    self.ui.m_pBullingbg:setVisible(false)
    self.ui.m_pAdd:setVisible(false)
    self.ui.m_pNode:removeAllChildren()
end

function OptionalWeekCardBoxPrefab:onBtnChoose()
    self:getMgrIns():removeLocalBoxData(self.m_nIdx)
end

function OptionalWeekCardBoxPrefab:blinkNode()
    local function callback()
    end 
    local blink = cc.Blink:create(1, 3)
    local func = cc.CallFunc:create(callback)
    self.ui.m_pItem:stopAllActions()
    self.ui.m_pItem:runAction(cc.Sequence:create(blink, func))
end

return OptionalWeekCardBoxPrefab
