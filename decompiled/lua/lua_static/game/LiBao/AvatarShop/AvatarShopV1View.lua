-- @Author: tangwen
-- @Desc:   新版皮肤商城界面
-- @Note:   None
--m_switchR2标签按钮区
local AvatarShopV1View = class("AvatarShopV1View", PopupBaseView)
require("game.avatar.AvatarController")

function AvatarShopV1View:ctor( btnInitIdx, avatar_type )
    self.btnInitIdx = btnInitIdx
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(self,"AvatarShopV1View.ccbi",0,viewSize,true,{})
    self.m_exchangeType = avatar_type or AvatarType_Diamond
    self:initView()
end

function AvatarShopV1View:onEnter(  )
    UIComponent:call("showPopupView", 1)
    self.ui.m_titleTxt:setString(getLang("9900289"))
end

function AvatarShopV1View:initView(  )
    self:setSwitch()
    --pad适配
    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.ui.nodeccb:setScale(1)
        self.ui.nodeccb:setPosition(cc.p(0,0))
    end
end

function AvatarShopV1View:getMgrIns(  )
    local tIns = self.m_mgrIns
    if not tIns then
        tIns = require("game.LiBao.AvatarShop.AvatarShopV1Mgr").getInstance()
        self.m_mgrIns = tIns
    end

    return tIns
end

function AvatarShopV1View:getModifyLibaoMgrIns(  )
    local modifyIns = self.m_modifyIns
    if not modifyIns then
        modifyIns = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
        self.m_modifyIns = modifyIns
    end
    return modifyIns
end

function AvatarShopV1View:setSwitch(  )
    --添加标签按钮根节点
    local switchR2 = self.m_switchR2
    if not switchR2 then
        switchR2 = cc.Node:create()
        local pa = self.ui.m_switchRoot:getParent(  )
        pa:addChild(switchR2)

        local ts = self.ui.m_switchRoot:getContentSize(  )
        local px,py = self.ui.m_switchRoot:getPosition(  )

        switchR2:setPosition( cc.p(px + ts.width/2,py - ts.height/2) )
        self.m_switchR2 = switchR2
    end

    --添加标签按钮
    local touchGroup = self.m_touchGroup
    if not touchGroup then
        -- local names = {getLang('9900290'),getLang('9900291'),getLang('9900292'),getLang('9900293')}
        local names = self:getSwitchNames()--标签名（推荐装扮，装扮礼包，兑换商城）
        local sw = self.ui.nodeccb:getContentSize().width
        local bw = sw / #names
        -- dump({btn_names=names,size_cfg={sw,56,bw}, initIdx = self.btnInitIdx},"cui-names:")
       -- self.btnInitIdx = self.btnInitIdx or 1
        if self.btnInitIdx and self.btnInitIdx > #names then
            self.btnInitIdx = 1
        end 
        touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,size_cfg={sw,56,bw}, initIdx = self.btnInitIdx},handler(self,self.toggleIdx))
        switchR2:addChild(touchGroup)
        self.m_touchGroup = touchGroup
    end
end

function AvatarShopV1View:isOpenDiamondDiscount(  )
    return self:getMgrIns():isOpenDiamondDiscount()
end

function AvatarShopV1View:_makeSwitchCfg( switchName,name )
    local pa = self.ui.m_contentRoot
    local tn = cc.Node:create()
    pa:addChild(tn)
    return {
        switchName = switchName,
        name = name,
        root = tn,
        conent = nil
    }
end

function AvatarShopV1View:getSwitchConfig(  )
    local switchCfg = self.m_switchCfg
    if not switchCfg then
        switchCfg = {}

        local tabList = self:getModifyLibaoMgrIns():getTabShowTypeBySort()
        local r2 = tabList[21]

        local has_sug_libao = #(r2 or {}) > 0
        local has_libao = #(r2 or {}) > 0
        local has_discount = self:isOpenDiamondDiscount()

        -- 崔家豪，关闭推荐礼包页，老版本开关
        if not AvatarController:getInstance():isFunOpenSkinMall() then
            if has_sug_libao then
                table.insert(switchCfg,self:_makeSwitchCfg('libao_suggest',getLang('9900290')))
            end
        end

        -- 礼包页
        if has_libao then
            table.insert(switchCfg,self:_makeSwitchCfg('libao_normal',getLang('9900293')))
        end

        -- 兑换页
        table.insert(switchCfg,self:_makeSwitchCfg('exchange',getLang('9900291')))

        -- 打折页
        if has_discount then
            table.insert(switchCfg,self:_makeSwitchCfg('discount',getLang('9900292')))
        end

        self.m_switchCfg = switchCfg
    end

    return switchCfg
end

--标签名
-- {
--     1 = "推荐装扮"
--     2 = "装扮礼包"
--     3 = "兑换商城"
-- }
function AvatarShopV1View:getSwitchNames(  )
    return table.filterKey(self:getSwitchConfig(),'name')
end

function AvatarShopV1View:toggleIdx( index )
    local switchCfg = self:getSwitchConfig()

    if not table.isNilOrEmpty( switchCfg ) then
        local cur_switch = switchCfg[index]
        local tn = cur_switch.conent
        if not tn then
            tn = self:makeContent(cur_switch)
            cur_switch.conent = tn

            if tn.setDynTitle then
                tn:setDynTitle(getLang("9900289"))
            end
        end

        for idx,v in ipairs(switchCfg) do
            v.root:setVisible( idx == index )
            v.root:setLocalZOrder( idx == index and 1 or 0 )
        end
    end
end

function AvatarShopV1View:makeContent( cur_switch )
    local tn
    if cur_switch.switchName == 'libao_suggest' then
        LogController:sendBiEvent("AvatarShop", {tag = "RecommendedDecorations",uid=PlayerInfoController:getUid(), time=getTimeStamp()})
        local libao_tab = self:getModifyLibaoMgrIns():getCurLiBaoMapInLua(self:getMgrIns():getSpecShowType())
        tn = Drequire('game.LiBao.AvatarShop.AvatarShopV1SkinLibao'):create(nil,libao_tab)
    elseif cur_switch.switchName == 'exchange' then
        LogController:sendBiEvent("AvatarShop", {tag = "RedeemingStore",uid=PlayerInfoController:getUid(), time=getTimeStamp()})
        --新老版本兑换商城开关
        if AvatarController:getInstance():isFunOpenSkinMall() then
            --新版装扮商城
            tn = Drequire('game.LiBao.AvatarShopV2.AvatarShopV2View').create(self.m_exchangeType)
        else
            --崔家豪，老版装扮商城
            tn = Drequire('game.LiBao.AvatarShop.AvatarShopV1Exchange').create(self.m_exchangeType)
        end
    elseif cur_switch.switchName == 'discount' then
        tn = cc.Node:create()
    else
        LogController:sendBiEvent("AvatarShop", {tag = "DecorationPack",uid=PlayerInfoController:getUid(), time=getTimeStamp()})
        local libao_tab = self:getModifyLibaoMgrIns():getTabShowTypeBySort()[21]
        tn = Drequire('game.LiBao.AvatarShop.AvatarShopV1SkinLibao'):create(nil,libao_tab)
    end
    cur_switch.root:addChild(tn)

    return tn
end

return AvatarShopV1View