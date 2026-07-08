--[[
    一键切换主界面
]] 
local QuickEquipmentMainView = class("QuickEquipmentMainView",
    function()
        return PopupBaseView:create()
    end
)
QuickEquipmentMainView.__index = QuickEquipmentMainView

local EquipCellColonmState = {
    Nomal = 0,       -- 正常
    CanBuy = 1,       -- 等级达到，可以购买
    VipUnlock = 2,       -- 等级未达到，跳转
}
local touchDelta = 100
-------------------------------------------- QucikEquipmentCell Start --------------------------------------------
local QucikEquipmentCell = class("QucikEquipmentCell", function()
    return cc.Layer:create()
end)

function QucikEquipmentCell:ctor( index )
    self:initCell(index)
    return self
end

function QucikEquipmentCell:initCell( index )
    --初始化界面
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "QuickEquipmentMainCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        Dprint("ActivityBankView loadccb error")
        return false
    end
    self:addChild(nodeccb)

    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)

    self.v_index = index

    -- 背景图
    local _picIndex = self.v_index % 3
    if _picIndex==0 then
        _picIndex = 3
    end
    local pngName = "quickEquipSetting_".._picIndex..".png"
    local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pngName)
    if (ret) then
        self.m_monthCardBg:setSpriteFrame(CCLoadSprite:call("loadResource", pngName))
    else
        self.m_monthCardBg:setSpriteFrame(CCLoadSprite:call("loadResource", "yue_ka.png"))
    end
    self.m_nowColomnState = EquipCellColonmState.Nomal
    self:initCell2()    
end

function QucikEquipmentCell:initCell2()
    self.v_data = {}
    self.v_data = QuickEquipmentController.getInstance():getGroupData(self.v_index)
    self.m_name:setString(self.v_data.title)

    if CCCommonUtilsForLua:isFunOpenByKey('user_onekey_reload_switch') then
        self.m_nodeBtn1:setVisible(false)
        self.m_nodeBtn2:setVisible(true)
        self.m_renameSpr:setVisible(true)
        self.m_btnRename:setEnabled(true)

        self.m_labelEquip:setString(getLang("173105"))    --173105=切换装备
        self.m_labelTalent:setString(getLang("173106"))   --173106=切换天赋
        local _changeNum = QuickEquipmentController.getInstance():checkChangeData(self.v_index)
        if _changeNum and _changeNum > 0 then
            self.m_labelPrice:setString(tostring(_changeNum*1000))
        else
            self.m_labelPrice:setString(getLang("103672"))  --103672=免费
        end

        if self.v_data.vipLv then
            local _isLock = GlobalDataCtr.getPlayerVipLevel()<self.v_data.vipLv
            self.m_nodeLock:setVisible(_isLock)
            if _isLock then
                self.m_unlockTip:setString(getLang('173107',self.v_data.vipLv))             --173107=VIP等级达到{0}级后解锁
            end
        end
    else
        self.m_nodeBtn1:setVisible(true)
        self.m_nodeBtn2:setVisible(false)
        self.m_renameSpr:setVisible(false)
        self.m_nodeLock:setVisible(false)
        self.m_btnRename:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.m_btnSet1, getLang("101218"))           --101218=设置
        CCCommonUtilsForLua:setButtonTitle(self.m_btnChangeAll, getLang("9401042"))     --9401042=使用
        self.m_name:setPositionX(self.m_renameSpr:getPositionX())
    end
    
    self.m_btnChangeTalent:setEnabled(true)
    self.m_labelEquip:setString(getLang("173105"))    --173105=切换装备
    self.m_labelEquip:setPositionY(40)
    self.m_labelBuyCol1:setVisible(false)
    self.spr_labelBuyCol:setVisible(false)
    self.m_labelBuyCol2:setVisible(false)
    self.m_labelTalent:setColor(cc.c3b(255, 255, 255))
    self.m_labelPrice:setColor(cc.c3b(255, 225, 0))

    --添加最近一次使用标志

    local lastUse = cc.UserDefault:getInstance():getIntegerForKey("QuickEquipmentMainCell_LastUseIndex" .. utils.getSelfUid(), 0)
    if lastUse ~= 0 and lastUse == self.v_index then
        self.sprXufei:setVisible(true)
    else
        self.sprXufei:setVisible(false)
    end
        -- dump(QuickEquipmentController.getInstance().v_groupData, "QuickEquipmentController.getInstance().v_groupData")
        -- dump(QuickEquipmentController.getInstance().v_groupPrice, "QuickEquipmentController.getInstance().v_groupPrice")


    if CCCommonUtilsForLua:isFunOpenByKey("New_user_onekey_reload_switch") then
        --英雄/领主装备缺失提示信息
        local equipLackTbl = QuickEquipmentController.getInstance():getEquipLackTbl()
        Dprint("v_index ", self.v_index)
        local curIndex = self.v_index
        self.node_lack:setVisible(false)
        CCCommonUtilsForLua:call("setSpriteGray", self.m_monthCardBg, false)
        --添加粒子效果
        if not self.m_nodeBtn2:getChildByTag(1) then
            local baseNode = cc.Node:create()
            self.m_nodeBtn2:addChild(baseNode)
            baseNode:setPosition(cc.p(self.m_btnSet2:getPositionX(),self.m_btnSet2:getPositionY()))
            baseNode:setTag(1)
            for i=1,4 do
                if i ~= 2 then
                    local resName = "ShengWangTa_" .. i
                    local particle = ParticleController:call("createParticle", resName)
                    particle:setContentSize(cc.size(99999, 99999))
                    baseNode:addChild(particle)
                end
            end
            baseNode:setVisible(false)
        end

        self.m_btnChangeEquip:setEnabled(true)
        if equipLackTbl[curIndex] then
            local allEquipLackNum = tonumber(equipLackTbl[curIndex].generalLackEquipNum) + tonumber(equipLackTbl[curIndex].heroLackEquipNum) + tonumber(equipLackTbl[curIndex].crystalLackNum)
            local allCrystalLackNum = tonumber(equipLackTbl[curIndex].crystalLackNum)
            if allEquipLackNum > 0 then
                self.node_lack:setVisible(true)
                self.node_lack:getChildByTag(1):setVisible(true)
                self.node_lack:getChildByTag(1):setString(getLang("173146", allEquipLackNum))-- 173146={0}个装备未配置
                -- 是否全无配置
                if equipLackTbl[curIndex].heroDetail then
                    dump(equipLackTbl[curIndex], "equipLackTbl[curIndex]")
                    Dprint("equipLackTblequipLackTbl 1")
                    local isheroAllLack = true
                    for k,v in pairs(equipLackTbl[curIndex].heroDetail) do
                        if tonumber(v) < 6 then
                            isheroAllLack = false
                            break
                        end
                    end
                    if isheroAllLack and tonumber(equipLackTbl[curIndex].generalLackEquipNum) + tonumber(equipLackTbl[curIndex].crystalLackNum) == 8 then
                        CCCommonUtilsForLua:call("setSpriteGray", self.m_monthCardBg, true)
                        self.m_btnChangeEquip:setEnabled(false)
                        self.m_nodeBtn2:getChildByTag(1):setVisible(true)
                    end
                else
                    --英雄无配置
                    if tonumber(equipLackTbl[curIndex].generalLackEquipNum) + tonumber(equipLackTbl[curIndex].crystalLackNum) == 8 then
                        CCCommonUtilsForLua:call("setSpriteGray", self.m_monthCardBg, true)
                        self.m_btnChangeEquip:setEnabled(false)
                        self.m_nodeBtn2:getChildByTag(1):setVisible(true)
                    end
                end
            else
                -- self.node_lack:getChildByTag(1):setVisible(false)
            end
            if allCrystalLackNum > 0 then
                self.node_lack:setVisible(true)
                self.node_lack:getChildByTag(2):setVisible(true)
                self.node_lack:getChildByTag(2):setString(getLang("173145"))-- 173145=龙语未配置
            else
                -- self.node_lack:getChildByTag(2):setVisible(false)
            end

            local allEquipLackNum = tonumber(equipLackTbl[curIndex].generalLackEquipNum) + tonumber(equipLackTbl[curIndex].heroLackEquipNum) + tonumber(equipLackTbl[curIndex].crystalLackNum)
            local allCrystalLackNum = tonumber(equipLackTbl[curIndex].crystalLackNum)
            local allEquipNum = 8
            if equipLackTbl[curIndex].heroDetail then
                for k,v in pairs(equipLackTbl[curIndex].heroDetail) do
                    allEquipNum = allEquipNum + 6
                end
            end 
            self.node_lack:setVisible(true)
            self.node_lack:getChildByTag(1):setString(getLang("173149"))-- 173149=已配置装备：{0}/{1}
            self.node_lack:getChildByTag(2):setString(getLang("173150"))-- 173150=已配置龙语：{0}/{1}
            
            self.node_lack:removeChildByTag(3)
            self.node_lack:removeChildByTag(4)

            

            
            local tempColor = "<c fc0107ff>" -- 红
            if allEquipLackNum == 0 then
                tempColor = "<c ffffffff>" -- 白
            end
            local dateLabel = IFHyperlinkText:call("create","<s 18>" .. tempColor .. (allEquipNum - allEquipLackNum) .. "<c ffffffff>" .. "/" ..  allEquipNum,cc.size(100,0), false, false)
            self.node_lack:addChild(dateLabel)
            dateLabel:setTag(3)
            dateLabel:setAnchorPoint(cc.p(0, 0.5))
            dateLabel:setPositionY(self.node_lack:getChildByTag(1):getPositionY())
            dateLabel:setPositionX(self.node_lack:getChildByTag(1):getPositionX())

            local tempColor = "<c fc0107ff>" -- 红
            if allCrystalLackNum == 0 then
                tempColor = "<c ffffffff>" -- 白
            end

            local dateLabel2 = IFHyperlinkText:call("create","<s 18>" .. tempColor .. (1 - allCrystalLackNum) .. "<c ffffffff>" .. "/" .. 1,cc.size(100,0), false, false)
            self.node_lack:addChild(dateLabel2)
            dateLabel2:setTag(4)
            dateLabel2:setAnchorPoint(cc.p(0, 0.5))
            dateLabel2:setPositionY(self.node_lack:getChildByTag(2):getPositionY())
            dateLabel2:setPositionX(self.node_lack:getChildByTag(2):getPositionX())

            if allEquipLackNum == allEquipNum and allCrystalLackNum == 1 then
                self.m_btnChangeEquip:setEnabled(false)
                self.m_labelEquip:setString(getLang("173147"))--173147=未配置
            end

        end
        if not self:getDataInfo() then
            --未激活状态下 置灰
            CCCommonUtilsForLua:call("setSpriteGray", self.m_monthCardBg, not self:getDataInfo())
            CCCommonUtilsForLua:call("setSpriteGray", self.spr_gold, not self:getDataInfo())
        
            --未激活状态下
            self.m_btnChangeTalent:setEnabled(false)
            self.m_labelPrice:setColor(cc.c3b(155, 155, 155))
            self.m_labelTalent:setColor(cc.c3b(155, 155, 155))

            self.m_labelEquip:setString(getLang("173142")) -- 173142=激活
            self.m_labelEquip:setPositionY(55)

            --获取vip等级
            local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
            local SVIPLevel = playerInfo:getProperty("SVIPLevel")
            local vipPoints = playerInfo:getProperty("vipPoints")
            local vipLevel = VipUtil:call("getVipLevel", vipPoints) + SVIPLevel
            Dprint("vipLevelvipLevel ", vipLevel)

            if QuickEquipmentController.getInstance().v_groupData[self.v_index] and QuickEquipmentController.getInstance().v_groupData[self.v_index].vipLv and tonumber(QuickEquipmentController.getInstance().v_groupData[self.v_index].vipLv) <= vipLevel then
                self.m_nowColomnState = EquipCellColonmState.CanBuy
                --等级达到，可以解锁，显示价格
                self.spr_labelBuyCol:setVisible(true)
                self.m_labelBuyCol2:setVisible(true)
                if QuickEquipmentController.getInstance().v_groupPrice[self.v_index] then 
                    self.m_labelBuyCol2:setString(QuickEquipmentController.getInstance().v_groupPrice[self.v_index])
                end
            else
                --等级不够，跳转vip界面
                self.m_nowColomnState = EquipCellColonmState.VipUnlock
                self.m_labelBuyCol1:setVisible(true)
                if tonumber(QuickEquipmentController.getInstance().v_groupData[self.v_index].vipLv) <= 10 then
                    -- 173143  VIP等级
                    self.m_labelBuyCol1:setString(getLang("173143", QuickEquipmentController.getInstance().v_groupData[self.v_index].vipLv)) 
                else
                    -- 173144  SVIP等级
                    self.m_labelBuyCol1:setString(getLang("173144", tonumber(QuickEquipmentController.getInstance().v_groupData[self.v_index].vipLv) - 10)) 
                end
            end
        end
    end
end

function QucikEquipmentCell:refresh(data)
    local index = tolua.cast(data,"CCInteger"):getValue()
    Dprint('QucikEquipmentCell:refresh', index)
    -- if index==self.v_index then
        self:initCell2()
    -- end
end

function QucikEquipmentCell:refreshLastUseShow(data)
    local index = tolua.cast(data,"CCInteger"):getValue()
    if index==self.v_index then
        self.sprXufei:setVisible(true)
    else
        self.sprXufei:setVisible(false)
    end
end

function QucikEquipmentCell:onEnter(  )
    Dprint('QucikEquipmentCell:onEnter')
    registerScriptObserver(self, self.refresh, 'QucikEquipmentCell:refresh')
    registerScriptObserver(self, self.refresh, 'QuickEquipmentMainCell_LastUseIndex')
end

function QucikEquipmentCell:onExit(  )
    unregisterScriptObserver(self, 'QucikEquipmentCell:refresh')
    unregisterScriptObserver(self, 'QuickEquipmentMainCell_LastUseIndex')
end

function QucikEquipmentCell:onTouchBegan(x, y)
    self.m_touchType = 1
    self.m_startTouchPt = cc.p(x, y)
    if self.v_data.vipLv and GlobalDataCtr.getPlayerVipLevel()<self.v_data.vipLv then
        self.touchBeganX = x
        self.touchBeganY = y
        return true
    end
    return nil
end

function QucikEquipmentCell:onTouchMoved(x, y)
    if self.m_touchType == 1 then
        if ccpSquareDistance(self.m_startTouchPt, cc.p(x, y)) > touchDelta then
            self.m_touchType = 0
        end
    end
end

function QucikEquipmentCell:onTouchEnded(x, y)
    Dprint('QucikEquipmentCell:onTouchEnded')
    if (1 == self.m_touchType and isTouchInside(self.m_monthCardBg, self.touchBeganX, self.touchBeganY)) then
        local function confirm()
            local vipView = Drequire("game.Vip.VipDetailView"):create()
            PopupViewController:addPopupInView(vipView)
        end
        --173108=您的VIP等级过低，无法开启该分组\n点击按钮立即前往提高VIP等级！
        local view = YesNoDialog:show(getLang("173108", self.v_vipLimitMin), confirm)
        YesNoDialog:showCancelButton(view)
    end
end

function QucikEquipmentCell:getDataInfo()
    return QuickEquipmentController.getInstance():getSettingList(self.v_index)
end

-- 设置
function QucikEquipmentCell:onClickSet()
    if not self:getDataInfo() then
        return LuaController:flyHint("", "", getLang("114110"))
    end

    -- 设置数据
    if CCCommonUtilsForLua:isFunOpenByKey("New_user_onekey_reload_switch") then
        local view = Drequire("game.QuickEquipment.QuickEquipmentDetailView_v2"):create(self.v_index)
        PopupViewController:addPopupInView(view)
    else
        local view = Drequire("game.QuickEquipment.QuickEquipmentHeroListView"):create(self.v_index)
        PopupViewController:addPopupInView(view)
    end
    -- local view = Drequire("game.QuickEquipment.QuickEquipmentErrorView"):create('equip')
    -- PopupViewController:addPopupView(view)
end

-- 切换全部
function QucikEquipmentCell:onClickChangeAll()
    if QuickEquipmentController.getInstance():isCanChange(self.v_index) then
        local num = 0
        local changeNum = QuickEquipmentController.getInstance():checkChangeData(self.v_index)
        if changeNum > 0 then
            num = changeNum*1000
        end
        local function confirm()
            if num > GlobalDataCtr.getPlayerGold() then
                LuaController:flyHint("", "", getLang("111909"))
                return
            end
           QuickEquipmentController.getInstance():startReloadInfo(self.v_index) 
        end

        local tips = getLang("9401045", num)    --9401045=您是否要切换到此组合？\n本次切换花费：{0}金币
        local view = YesNoDialog:show(tips, confirm)
        YesNoDialog:showCancelButton(view)
    end
end

-- 切换装备
function QucikEquipmentCell:onClickChangeEquip(  )
    Dprint("self.m_nowColomnState ", self.m_nowColomnState)
    if CCCommonUtilsForLua:isFunOpenByKey("New_user_onekey_reload_switch") and self.m_nowColomnState == EquipCellColonmState.CanBuy then
        -- 可以购买
        local function confirmFunc()
            QuickEquipmentController.getInstance():buyColumn()
        end
        local dialog = YesNoDialog:call("show", getLang("9500091", QuickEquipmentController.getInstance().v_groupPrice[self.v_index], self.v_index), cc.CallFunc:create(confirmFunc))--9500091=是否确认花费{0}金币解锁一键切换第{1}个栏位？

        
    elseif CCCommonUtilsForLua:isFunOpenByKey("New_user_onekey_reload_switch") and self.m_nowColomnState == EquipCellColonmState.VipUnlock then
        --打开VIP
        local vipView = Drequire("game.Vip.VipDetailView"):create()
        PopupViewController:addPopupInView(vipView)
    elseif self.m_nowColomnState == EquipCellColonmState.Nomal then
        if QuickEquipmentController.getInstance():isCanChange(self.v_index) then
            -- 若有英雄处于城堡外时
            local _heroList = QuickEquipmentController.getInstance():getHeroList()
            for i,v in ipairs(_heroList) do
                if v.hero then
                    if v.hero.state==HeroState.March            -- 出征
                        or v.hero.state==HeroState.Garrison then     -- 驻守
                        YesNoDialog:show(getLang('173109'))   --173109=您有出征队列处于城外，无法切换装备。
                        return
                    end
                    if v.hero.state==HeroState.Captured or v.hero.state==HeroState.Dead then     -- 被俘虏 或者死亡
                        local function fun1(  )
                            local heroId = v.hero.id
                            local data =  
                            { 
                                [1]  =  heroId
                            }
                            local lua_path = "game.hero.NewUI_v2.HeroMainView"
                            local view = Drequire(lua_path):create(heroId, data, false)
                            PopupViewController:addPopupInView(view)
                        end
                        --173151=您有英雄被囚禁，无法切换装备。
                        --173153=您有英雄死亡，无法切换装备。
                        local tempDialog = getLang("173151")
                        if v.hero.state==HeroState.Dead then
                            tempDialog = getLang("173153")
                        end
                        local dia = YesNoDialog:call("show", tempDialog, cc.CallFunc:create(fun1))
                        dia:call("showCancelButton")
                        dia:call("setNoButtonTitle", getLang("confirm"))
                        dia:call("setYesButtonTitle", getLang("115018"))-- 115018=查看
                        return
                    end
                end
            end

            --需求变更，若装备丢失，不提示
            -- 若预设的某件装备丢失时
            -- local _allEquip = ''
            -- for i = 0, 6 do
            --     local idList = EquipmentController:call("FindEquipmentsByType",i)
            --     for _, key in pairs(idList) do
            --         _allEquip = _allEquip..key..';'
            --     end
            -- end
            -- Dprint('QucikEquipmentCell:onClickChangeEquip _allEquip',_allEquip)
            -- for k,v in pairs(self:getDataInfo()) do
            --     local _equip = v.equip
            --     local _list = string.split(v.equip, ';')
            --     if _list then
            --         for i,v in ipairs(_list) do
            --             if string.match(_allEquip,v)~=v then
            --                 YesNoDialog:show(getLang('173109'))   --173109=您有出征队列处于城外，无法切换装备。
            --                 return
            --             end
            --         end
            --     end
            -- end

            -- 
            local function confirm()
                QuickEquipmentController.getInstance():reqReloadEquip(self.v_index) 
            end
            
            local _tips = getLang("173110", self.v_data.title)  -- 173110=您现在要启用{0}中预设的领主&英雄装备吗？
            YesNoDialog:show(_tips, confirm)
        end
    end
    cc.UserDefault:getInstance():setIntegerForKey("QuickEquipmentMainCell_LastUseIndex" .. utils.getSelfUid(), self.v_index)
    cc.UserDefault:getInstance():flush()
    CCSafeNotificationCenter:postNotification("QuickEquipmentMainCell_LastUseIndex",CCInteger:create(self.v_index))
end

-- 切换天赋
function QucikEquipmentCell:onClickChangeTalent(  )
    if QuickEquipmentController.getInstance():isCanChange(self.v_index) then
        local _changeNum = QuickEquipmentController.getInstance():checkChangeData(self.v_index)
        -- 金币不足
        if _changeNum > 0 then
            _changeNum = _changeNum*1000
            if _changeNum > GlobalDataCtr.getPlayerGold() then
                YesNoDialog:show(getLang('173128'))  -- 173128=你的金币不足，无法切换
                return
            end
        end

        -- 
        local function confirm()
           QuickEquipmentController.getInstance():reqReloadTalent(self.v_index) 
        end

        local _tips = getLang("173129", self.v_data.title)    -- 173129=您确认要将领主和英雄天赋更换至至预设{0}吗？
        if _changeNum>0 then
            YesNoDialog:call("showButtonAndGold", _tips, cc.CallFunc:create(confirm), getLang("101274"), _changeNum)     --101274=确定
        else
            YesNoDialog:show(_tips, confirm)
        end
    end
end

-- 更改标题
function QucikEquipmentCell:onClickRename(  )
    local view = Drequire("game.QuickEquipment.QuickEquipmentRename"):create(self.v_index)
    PopupViewController:addPopupView(view)
end
-------------------------------------------- QucikEquipmentCell End --------------------------------------------

function QuickEquipmentMainView:create()
	local view = QuickEquipmentMainView.new()
	if view:initView() == false then
		return nil
	end
  	return view
end

function QuickEquipmentMainView:initView()
    if self:init(true) == false then
		dump("QuickEquipmentMainView init error")
    	return false
	end
    self.m_isFirstIn = true
	self:setHDPanelFlag(true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 6, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 500, true)
    if CCLoadSprite:call("loadDynamicResourceByName", "newHero") then
        CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")
    end

    local proxy = cc.CCBProxy:create()
    local ccbiURL = "QuickEquipmentMainView.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("QuickEquipmentMainView loadccb Lua_GoldAdCommonCell error")
        return false
    end
    local realSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(realSize)
    self:addChild(nodeccb)

	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    registerNodeEventHandler(self)

    if self.m_bIsPad then
        nodeccb:setScale(2.4)
        nodeccb:setPosition((realSize.width-640)*0.5, (realSize.height-852)*0.5)
        addWrapSprite(self.m_bg, "technology_09.png", self.m_bg:getPositionY())
    else
        local extH = self:getExtendHeight()
        nodeccb:setPositionY(extH)

        local size = self.m_infoList:getContentSize()
        self.m_infoList:setContentSize(cc.size(size.width, size.height + extH))
        addWrapSprite(self.m_bg, "technology_09.png", self.m_bg:getPositionY() + extH)
    end


    if CCCommonUtilsForLua:isFunOpenByKey('user_onekey_reload_switch') then
        --173103=您可以在此预设/启用已预设的装备、天赋组合。
        self.m_descLabel:setString(getLang("173103"))
        --173104=当有英雄处于城外时，将无法使用装备切换功能
        self.m_descLabel2:setString(getLang("173104"))
    else
        --9401040=您可以在此预设多套装备、天赋、龙语组合，方便您在不同情况下及时切换。
        self.m_descLabel:setString(getLang("9401040"))
        -- self:initScrollView()
    end

    -- 取一下设置数据
    QuickEquipmentController.getInstance():initSettingListData()

    return true
end

function QuickEquipmentMainView:onEnter()
    Dprint('QuickEquipmentMainView:onEnter')
    self:setTitleName(getLang("9400954"))   --9400954=一键切换
    -- local _data = QuickEquipmentController.getInstance():getGroupData()
    -- if #_data>0 then
    --     self:initScrollView()
    -- end
    registerScriptObserver(self, self.initScrollView, 'QuickEquipmentMainView:initScrollView')
    if not self.m_isFirstIn then
        self:initScrollView()
    end
end

function QuickEquipmentMainView:onExit()
    Dprint('QuickEquipmentMainView:onExit')
    unregisterScriptObserver(self, 'QuickEquipmentMainView:initScrollView')
end

function QuickEquipmentMainView:initScrollView()
    Dprint('QuickEquipmentMainView:initScrollView')
    self.m_isFirstIn = false
    self.m_infoList:removeAllChildren()
    -- 基本信息描述滑动
    local scrollView = cc.ScrollView:create()
    local viewSize = self.m_infoList:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.m_infoList:addChild(scrollView)

    local _data = QuickEquipmentController.getInstance():getGroupData()
    local _size = #_data
    local _height = 0
    for i = 1, _size do
        local _node = QucikEquipmentCell.new(i)
        local _cellHeight = _node.m_root:getContentSize().height
        scrollView:addChild(_node)
        _node:setPositionY(_cellHeight * (_size-i))
        _height = _height + _cellHeight
    end
    scrollView:setContentSize(cc.size(viewSize.width, _height))
    scrollView:setContentOffset(cc.p(0, viewSize.height - _height))
    if _height <= viewSize.height then
        scrollView:setTouchEnabled(false)
    end
end

function QuickEquipmentMainView:onTouchBegan(x, y)
    return true
end

function QuickEquipmentMainView:onTouchMoved(x, y)

end

function QuickEquipmentMainView:onTouchEnded(x, y)
end

return QuickEquipmentMainView

