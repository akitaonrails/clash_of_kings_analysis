-- @Author:fenghaibin 
-- @Date: 2022-07-05
-- @Description: 不稳定智慧商店 确认框

local superClass = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua_New")
local PropRecyclingShopConfirm = class("PropRecyclingShopConfirm", superClass)

function PropRecyclingShopConfirm:create(params,tbl,needConfirm)
    local ret = PropRecyclingShopConfirm.new()
    ret.changeTitle = self.changeTitle
    ret.onEnter = self.onEnter
    ret.onExit = self.onExit
    ret.onUseClick = self.onUseClick
    ret.onTouchEnded = self.onTouchEnded
	ret.m_storeData = tbl
	ret.m_needConfirm = needConfirm
    
    Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua1_ui"):create(ret, 1)
   
   -- Drequire("game.activity.PropRecycling.PropRecyclingShopConfirm_ui"):create(ret, 1)
    if ret:initView(params) == false then
        return nil
    end
    return ret
end

function PropRecyclingShopConfirm:initView(params)
    superClass.initView(self, params)
    -- self.ui.m_infoLabel:setString('')
    self.m_costItemName = getLang("52802819")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang('150332'))
    self.ui.m_costNode:setVisible(false)
    self:changeTitle(self.m_curNum)
    self.ui.m_infoLabel:setColor(cc.c3b(212, 199, 150))
    return true
end

function PropRecyclingShopConfirm:changeTitle( num )
    local costNum = CC_CMDITOA(num * self.m_singlePoint)
    -- 52045670=消耗{0}个{1}兑换{2}份该道具
    self.ui.m_infoLabel:setString(getLang('52045670', costNum, self.m_costItemName, num))
end

return PropRecyclingShopConfirm