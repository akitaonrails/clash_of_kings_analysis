-- @Author: tangwen
-- @Desc:   新版皮肤商城界面
-- @Note:   None
local superClass = Drequire("game.LiBao.LibaoTabGroupView")
local AvatarShopV1SkinLibao = class("AvatarShopV1SkinLibao", superClass)

function AvatarShopV1SkinLibao:create( firstPageId,libaoTab )  
    CCLoadSprite:call("loadDynamicResourceByName", 'AvatarShopV1_face')
    local view = AvatarShopV1SkinLibao.new()
    view.m_libaoTab = libaoTab
    if view:initView() == false then
        return nil
    end

    view:postInitView()
    return view
end

function AvatarShopV1SkinLibao:onEnter()
    UIComponent:call("showPopupView", 1)
    superClass.onEnter(self)
end

function AvatarShopV1SkinLibao:postInitView(  )
    self:hideOldUI()
    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.m_ccbNode:setScale(1)
        self.m_ccbNode:setPosition(cc.p(0,0))
    end
end

function AvatarShopV1SkinLibao:getMgrIns(  )
    local tIns = self.m_mgrIns
    if not tIns then
        tIns = require("game.LiBao.AvatarShop.AvatarShopV1Mgr").getInstance()
        self.m_mgrIns = tIns
    end

    return tIns
end

function AvatarShopV1SkinLibao:getModifyLibaoMgrIns(  )
    local modifyIns = self.m_modifyIns
    if not modifyIns then
        modifyIns = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
        self.m_modifyIns = modifyIns
    end
    return modifyIns
end

function AvatarShopV1SkinLibao:hideOldUI(  )
    local t = {
        self.m_TabListNode,
        self.m_switchRoot,
        self.m_split1,
    }

    for _,v in ipairs(t) do
        v:setVisible(false)
    end
end

function AvatarShopV1SkinLibao:initExchangeInfo()
    -- local tabList = self:getModifyLibaoMgrIns():getTabShowTypeBySort()
    -- local r2 = tabList[21]

    self.tabItemList = {clone(self.m_libaoTab)}
    self.groupList = {}
    self.beSortList = {}
end

function AvatarShopV1SkinLibao:canShowLibaoInfo(  )

    return self:getParent():isVisible()
end

function AvatarShopV1SkinLibao:setDynTitle( txt )
    self.m_titleTxt:setString(txt)
end

function AvatarShopV1SkinLibao:getDotResPng(  )
    local sf,def = utils.getSafeSpriteFrame( 'AvatarShopV1_02.png', "Gold_02_gold_new.png" )
    if def then
        return "Gold_02_gold_new.png" , "Gold_01_gold_new.png"
    else
        return 'AvatarShopV1_02.png', 'AvatarShopV1_03.png'
    end
end

function AvatarShopV1SkinLibao:onTouchBegan(x, y)
    return self:getParent(  ):isVisible(  )
end

return AvatarShopV1SkinLibao