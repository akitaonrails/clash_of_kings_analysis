--[[
Description: 骑士之剑功能主界面
Author: HanXiaoQiang
Date: 2020-08-11 15:07:51
LastEditTime: 2020-09-15 10:25:18
LastEditors: HanXiaoQiang
--]]

local SwordOfKnightMainView = class("SwordOfKnightMainView",PopupBaseView)
local CONST_DATA = Drequire("game.swordOfKnight.models.SwordOfKnightConstData")
SwordOfKnightMainView.__index = nil

--index nil/1 石中剑 2湖中剑
function SwordOfKnightMainView:ctor(index)
    CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
    CCLoadSprite:call("loadDynamicResourceByName", "SwordOfKnight_face")
    utils.getExtendClass( "Template_ui" ):create(self,"SOKMainView.ccbi",5,nil,true,
        {"onClickBtn1","onClickBtn2","onClickClose","onClickFaqBtn","onClickBagBtn", "onClickTipsBtn", 'onClickHero'})
    self.control = require('game.swordOfKnight.SwordOfKnightController').getInstance()
    self.sokModel = self.control:getSOKModel()
    self.m_btnIndex = index == nil and 1 or index
    self.m_swordSListData = {}
    self.m_swordSList = {}
    self.m_swordHList = {}
    self.ui.m_titleTxt:setString(getLang('52015001'))--52015001=骑士之剑
    self.ui.m_btnLabel1:setString(getLang('52015002')) --52015002=石中剑
    self.ui.m_btnLabel2:setString(getLang('52015003')) --52015003=湖中剑
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_bagBtn, getLang('160327')) --160327=去背包
    --湖中剑开关
    self.ui.m_tabNode:setVisible(isFunOpenByKey('sword_of_lake_goddess'))
    self:initView()
end

function SwordOfKnightMainView:initView()    
    local function createScroll(viewSize)
        local scrollView = cc.ScrollView:create()
        scrollView:setViewSize(viewSize)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setPosition(cc.p(0,0))
        scrollView:setDirection(1)
        scrollView:setClippingToBounds(true)
        scrollView:setBounceable(true)
        return scrollView
    end
    local listSize = self.ui.m_propsNode:getContentSize()
    self.propsScrollView = createScroll(listSize)
    self.ui.m_propsNode:addChild(self.propsScrollView)   

end

function SwordOfKnightMainView:refreshView()
    self.ui.m_btn1:setEnabled(self.m_btnIndex ~= 1)
    self.ui.m_btn2:setEnabled(self.m_btnIndex ~= 2)
    local iconName = self.m_btnIndex == 1 and "swordOfKnight_BG1.png" or "swordOfKnight_BG2.png"
    local sf = CCLoadSprite:call("getSF",iconName)
    if sf and self.showBGAnim then        
        self.ui.m_swordBGSpr:stopAllActions()
        local fade_out = cc.FadeTo:create(0.25,80)
        local fade_in = cc.FadeTo:create(0.25,255)
        local func = cc.CallFunc:create(function()
            self.ui.m_swordBGSpr:setSpriteFrame(sf)
            self:addSwordIcons()
        end)
        self.ui.m_swordBGSpr:runAction(cc.Sequence:create(fade_out,func,fade_in))
    else
        self.showBGAnim = true
        self:addSwordIcons()
    end

    self:addProsList() 
end

--添加剑心、剑身部件
function SwordOfKnightMainView:addSwordIcons()
    if self.m_btnIndex == 1 then
        self:addSwordSIcons()
    else
        self:addSwordHIcons()
    end
end

function SwordOfKnightMainView:addSwordSIcons( ... )
    -- 石中剑
    local SwordPartNode = Drequire("game.swordOfKnight.main.SwordPartIconS")
    self.ui.m_swordS:setVisible(true)
    self.ui.m_swordH:setVisible(false)
    --获取部件位置信息
    local partPos = CONST_DATA.SwordPartPos[self.m_btnIndex]
    --添加部件
    for k,v in ipairs(partPos) do
        local icon = self.m_swordSList[k]
        if not icon then
            icon = SwordPartNode.new()
            self.ui.m_swordS:addChild(icon)
            self.m_swordSList[k] = icon
        end
        icon:setPosition(ccp(0,0))
        icon:setScale(0.01)
        local delay = cc.DelayTime:create(k*0.15)            
        local move_to = cc.Spawn:create(cc.ScaleTo:create(0.45,1,1),cc.MoveTo:create(0.25,v))
        icon:stopAllActions()
        icon:runAction(cc.Sequence:create(delay,move_to))
        local info = self.m_swordSListData[k]
        icon:refresh(info)
    end
end

function SwordOfKnightMainView:addSwordHIcons( ... )
    -- 湖中剑
    local SwordPartNode = Drequire("game.swordOfKnight.main.SwordPartIconH")
    self.ui.m_swordH:setVisible(true)
    self.ui.m_swordS:setVisible(false)
    --获取部件位置信息
    local partPos = CONST_DATA.SwordPartPos[self.m_btnIndex]
    --添加部件
    for k,v in ipairs(partPos) do
        local icon = self.m_swordHList[k]
        if not icon then
            icon = SwordPartNode.new(1,k)
            self.ui.m_swordH:addChild(icon)
            self.m_swordHList[k] = icon
        end
        icon:setPosition(ccp(0,0))
        icon:setScale(0.01)
        local delay = cc.DelayTime:create(k*0.15)            
        local move_to = cc.Spawn:create(cc.ScaleTo:create(0.45,1,1),cc.MoveTo:create(0.25,v))
        icon:runAction(cc.Sequence:create(delay,move_to))
        icon:refresh()
    end
    self.ui.m_bagBtn:setScale(0)
    local scale_to = cc.ScaleTo:create(0.45,1,1)
    local delay = cc.DelayTime:create(0.55)
    self.ui.m_bagBtn:runAction(cc.Sequence:create(delay,scale_to))
end

function SwordOfKnightMainView:addProsList(  )
    -- 刷新属性
    local SOKMainProsItem = Drequire('game.swordOfKnight.main.SOKMainProsItem')
    local container = self.propsScrollView:getContainer()
    container:removeAllChildren()
    local node = cc.Node:create()
    container:addChild(node)
    local height = 0
    if self.m_btnIndex == 1 then
        --石中剑
        local activeInfo = self.sokModel:getSKnightActiveInfo()
        local item = SOKMainProsItem:create()
        item:setActiveInfoS(activeInfo)
        node:addChild(item)
        height = height-item:getContentSize().height
        item:setPositionY(height)
        --属性
        local pros = self.sokModel:getDefineSknightPros()
        for i,v in ipairs(pros) do
            item = SOKMainProsItem:create()
            item:setProsS(v)
            node:addChild(item)
            height = height-item:getContentSize().height
            item:setPositionY(height)
        end
    else
        --湖中剑

    end
    node:setPositionY(-height)
    local viewSize = self.propsScrollView:getViewSize()
    local contentSize = cc.size(viewSize.width, -height)
    self.propsScrollView:setContentSize(contentSize)
    self.propsScrollView:setContentOffset(ccp(0, viewSize.height - contentSize.height));
end

function SwordOfKnightMainView:onClickBtn1()
    if self.m_btnIndex ~= 1 then
        self.m_btnIndex = 1 
    end
    self:refreshView()
end

function SwordOfKnightMainView:onClickBtn2()
	if self.m_btnIndex ~= 2 then
        self.m_btnIndex = 2 
    end
    self:refreshView()
end

function SwordOfKnightMainView:onClickHero(  )
    -- 跳转到英雄列表
    PopupViewController:call("removeAllPopupView")

    local lua_path = "game.hero.NewUI_v2.HeroListView"
    local view = Drequire(lua_path):create(1) --1：英雄殿堂
    PopupViewController:call("addPopupInView", view)
end

function SwordOfKnightMainView:onClickClose()
	PopupViewController:call("goBackPopupView")
end

function SwordOfKnightMainView:onClickFaqBtn()
	--TODO 跳转网页
end


function SwordOfKnightMainView:onClickTipsBtn()
    local params = {}
    params.title = getLang("108730")    --108730=说明
    if self.m_btnIndex == 1 then
        params.info = getLang("52015020") --52015020=石中剑规则：\n1.石中剑等级由…
    else
        params.info = getLang("52015020") --52015020=石中剑规则：\n1.石中剑等级由…
    end
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function SwordOfKnightMainView:onClickBagBtn()
    self.control:openBagView()
end

function SwordOfKnightMainView:onWearListS( tbl )
    -- 石中剑列表
    self.m_swordSListData = self.sokModel:getWearListS()
    self.showBGAnim = false
    self:refreshView()
end

function SwordOfKnightMainView:onUpdateMain(  )
    -- 刷新主页面
    self.showBGAnim = false
    self:refreshView()
end

function SwordOfKnightMainView:onEnter()
    gNotifierCenter:listen(CONST_DATA.NOTIFI.SOKWearListS, self.onWearListS, self)
    gNotifierCenter:listen(CONST_DATA.NOTIFI.UpdateMainView, self.onUpdateMain, self)
    local cmdManager = self.control:getSOKCmd()
    cmdManager:reqSWearList()
end

function SwordOfKnightMainView:onExit()
    gNotifierCenter:ignoreScope(self)

    gNotifierCenter:printEvents()
end

return SwordOfKnightMainView