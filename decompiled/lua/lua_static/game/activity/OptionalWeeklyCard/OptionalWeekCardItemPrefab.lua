--[[
Author: zhaibin
Date: 2021-09-07 09:40:41
LastEditTime: 2021-09-07 09:41:48
LastEditors: zhaibin
Description: 
--]]
--[[
Author: zhaibin
Date: 2021-09-07 09:40:41
LastEditTime: 2021-09-07 09:41:18
LastEditors: zhaibin
Description: 
--]]
local OptionalWeekCardItemPrefab = class("OptionalWeekCardItemPrefab", cc.Node)
function OptionalWeekCardItemPrefab:ctor()
    self:setContentSize(94, 94)
    self:setAnchorPoint(0.5, 0.5)
    utils.getExtendClass( "Template_ui" ):create(self,"OptionalWeekCardItemPrefab.ccbi",0,nil,true,{'onBtnChoose'})   
    self:initPrefab()
end

function OptionalWeekCardItemPrefab:initPrefab()
    self.ui.m_pSeleted:setVisible(false)
    self.ui.m_pSeletedbg:setVisible(false)
    self.ui.m_pNode:removeAllChildren()    
    self:getMgrIns():getRefreshViewEvent():add(self.refreshView,self)
end

function OptionalWeekCardItemPrefab:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.OptionalWeeklyCard.OptionalWeeklyCardMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function OptionalWeekCardItemPrefab:setItemTypeAndIndex(nType, nIdx)
    self.m_nType = nType
    self.m_nIdx = nIdx    
    self:refreshItem()
end


function OptionalWeekCardItemPrefab:refreshItem()
    local itemArry = self:getMgrIns():getOptionalItemArry(self.m_nType)
    if table.isNilOrEmpty(itemArry) then
        return 
    end
    local info = itemArry[self.m_nIdx]
    if table.isNilOrEmpty(info) then
        return 
    end
    self.m_info = info
    local goods_icon = utils.makeGoodsIcon(info.itemId, info.itemNum,nil,{"icon_kuang.png",
    70,1,{cc.c3b(255, 255, 255),20} })
    goods_icon.m_sprNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
    self.ui.m_pNode:removeAllChildren()
    self.ui.m_pNode:addChild(goods_icon)
    self.m_itemNode = goods_icon
end

function OptionalWeekCardItemPrefab:refreshView()
  
    
    self._bSeleted = false
    if self.m_nType == 1 then
        local _localItemArry = self:getMgrIns():getLocalBoxData(self.m_nType)     
        if not table.isNilOrEmpty(_localItemArry) then
            for k = 1, 3 do
                if _localItemArry[k] == self.m_nIdx then
                    self._bSeleted = true 
                end
            end
        end   
    else
        local _localIdx = self:getMgrIns():getLocalBoxData(self.m_nType)     
        self._bSeleted = _localIdx == self.m_nIdx
    end

    self.ui.m_pSeleted:setVisible(self._bSeleted)
    self.ui.m_pSeletedbg:setVisible(self._bSeleted)
    if self.m_itemNode then
        self.m_itemNode.m_icong_bg:setVisible(not self._bSeleted)
    end
end

function OptionalWeekCardItemPrefab:onCleanup()
    self:getMgrIns():getRefreshViewEvent():remove(self.refreshView,self)
end

function OptionalWeekCardItemPrefab:onBtnChoose()
    local curLibaoIndex = self:getMgrIns():getCurrBuyLibaoIndex()
    if curLibaoIndex == 1 then
        if self.m_nType == 2 or self.m_nType == 3 then
            return 
        end 
    end

    if curLibaoIndex == 2 then
        if self.m_nType == 3 then
            return 
        end 
    end
    if self._bSeleted then
        self:getMgrIns():removeLocalBoxDataForItemBox(self.m_nType, self.m_nIdx)
    else
        self:getMgrIns():setLocalBoxData(self.m_nType, self.m_nIdx)
    end
    

end

return OptionalWeekCardItemPrefab
