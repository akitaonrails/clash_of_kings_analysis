--[[
    一键切换设置详情主界面
]]

local QuickEquipmentDetailView = class("QuickEquipmentDetailView",
    function()
        return PopupBaseView:create()
    end
)
QuickEquipmentDetailView.__index = QuickEquipmentDetailView

local layerViewLua = {
    "game.QuickEquipment.QuickEquipmentEquipView",  -- 装备
    "game.QuickEquipment.QuickEquipmentDetailTalentView",   -- 天赋
    "game.QuickEquipment.QuickEquipmentDetailKnightView",   -- 龙语
    "game.QuickEquipment.QuickEquipmentDetailDragonView",    -- 驻守龙
    "game.QuickEquipment.QuickEquipmentDetailArrayView",    -- 阵法
}

local layerViewLua_v2 = {
    "game.QuickEquipment.QuickEquipmentEquipView",  -- 装备
    "game.QuickEquipment.QuickEquipmentDetailTalentView_v2",   -- 天赋
    "game.QuickEquipment.QuickEquipmentDetailKnightView",   -- 龙语
    "game.QuickEquipment.QuickEquipmentDetailDragonView",    -- 驻守龙
    "game.QuickEquipment.QuickEquipmentDetailArrayView",    -- 阵法
}

function QuickEquipmentDetailView:create(heroInfo)
    local view = QuickEquipmentDetailView.new()
    Drequire("game.QuickEquipment.QuickEquipmentDetailView_ui"):create(view, 12)
    if view:initView(heroInfo) == false then
        return nil
    end
    return view
end

function QuickEquipmentDetailView:initView(heroInfo)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 500, true)
    registerNodeEventHandler(self)
    local size = self.ui.m_layerNode:getContentSize()

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab_1, getLang("190008"))      --190008=装备
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab_2, getLang("160112"))      --160112=天赋
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab_3, getLang("160297"))      --160297=龙语
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab_4, getLang("550073"))      --550073=驻守龙
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab_5, getLang("550071"))      --550071=阵法
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn_reset, getLang("111732"))     --111732=重置
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn_store, getLang("115035"))     --115035=保存

    self.ui.node_heroTitleBg:setVisible(false)
    self.ui.node_generalTitle:setVisible(false)
    local newChange = QuickEquipmentController.getInstance():getUserOneKeyChangeSetting()
    if CCCommonUtilsForLua:isFunOpenByKey("New_user_onekey_reload_switch") and not newChange then
        self.ui.m_btnTab_2:setVisible(false)
        self.ui.m_btnTab_4:setVisible(false)
        self.ui.m_btnTab_5:setVisible(false)
        -- 判断是否英雄显示俩个 or 三个
        if heroInfo.type == 1 then      --英雄
            self.ui.m_btnTab_1:setVisible(false)
            self.ui.m_btnTab_3:setVisible(false)
            self.ui.node_generalTitle:setVisible(false)
            self.ui.node_heroTitleBg:setVisible(true)
            self.ui.txt_heroTitle:setString(getLang("190008"))
        else  -- 领主
            local btnTbl = {self.ui.m_btnTab_1, self.ui.m_btnTab_3}
            if CCCommonUtilsForLua:isFunOpenByKey("onekey_talent") or CCCommonUtilsForLua:isFunOpenByKey("onekey_talent_v2") then
                table.insert(btnTbl, self.ui.m_btnTab_2)
            end

            self.ui.spr_btnSplit:setVisible(#btnTbl == 2)
            local width = 640 / #btnTbl
            for i,v in ipairs(btnTbl or {}) do
                v:setPreferredSize(cc.size(width, 56))
                v:setPositionX(width*(i - 0.5))
                v:setVisible(true)
            end
            self.ui.m_btnTab_3:setVisible(true)
            self.ui.node_heroTitleBg:setVisible(false)
            self.ui.node_generalTitle:setVisible(true)
            self:refreshView()
        end
    elseif newChange then
        local onekey_talent = CCCommonUtilsForLua:isFunOpenByKey("onekey_talent")
        local onekey_talent_v2 = CCCommonUtilsForLua:isFunOpenByKey("onekey_talent_v2")
        if onekey_talent then
            self.ui.m_btnTab_5:setVisible(false)
        elseif not onekey_talent_v2 then
            self.ui.m_btnTab_2:setVisible(false)
        end

        self.ui.m_btnTab_5:setVisible(not onekey_talent or onekey_talent_v2)

        if heroInfo.type ~= 1 then    -- 领主
            if onekey_talent_v2 then
                local width = 640 / 5
                for i = 1, 5 do
                    local btn = self.ui["m_btnTab_"..i]
                    btn:setPreferredSize(cc.size(width, 56))
                    btn:setPositionX(width*(i - 0.5))    
                end
            else
                local width = 640 / 4
                for i = 2, 5 do
                    local btn = self.ui["m_btnTab_"..i]
                    if i == 2 then
                        btn = self.ui["m_btnTab_1"]
                    elseif i == 5 and (onekey_talent or onekey_talent_v2) then
                        btn = self.ui.m_btnTab_2
                    end
                    btn:setPreferredSize(cc.size(width, 56))
                    btn:setPositionX(width*(i - 1.5))    
                end
            end
            self.ui.node_generalTitle:setVisible(true)
            self.ui.node_generalTitle:getChildByTag(1):setPositionX(self.ui.m_btnTab_1:getPositionX()+70)
            self.ui.node_generalTitle:getChildByTag(3):setPositionX(self.ui.m_btnTab_1:getPositionX()+70)
            self.ui.node_generalTitle:getChildByTag(2):setPositionX(self.ui.m_btnTab_3:getPositionX()+70)
            self.ui.node_generalTitle:getChildByTag(4):setPositionX(self.ui.m_btnTab_3:getPositionX()+70)
            self.ui.node_generalTitle:getChildByTag(5):setPositionX(self.ui.m_btnTab_4:getPositionX()+70)
            self.ui.node_generalTitle:getChildByTag(6):setPositionX(self.ui.m_btnTab_4:getPositionX()+70)
            self:refreshView()
        end
    else
        self.ui.m_btnTab_4:setVisible(false)
        self.ui.m_btnTab_5:setVisible(false)
        -- 判断是否英雄显示俩个 or 三个
        if heroInfo.type == 1 then      --英雄
            for i = 1, 2 do
                local btn = self.ui["m_btnTab_"..i]
                local width = 640 / 2
                btn:setPreferredSize(cc.size(width, 56))
                btn:setPositionX(width*(i - 0.5))
            end
            self.ui.m_btnTab_3:setVisible(false)
        else  -- 领主
            for i = 1, 3 do
                local btn = self.ui["m_btnTab_"..i]
                local width = 640 / 3
                btn:setPreferredSize(cc.size(width, 56))
                btn:setPositionX(width*(i - 0.5))
            end
            self.ui.m_btnTab_3:setVisible(true)
        end
    end

    self.v_tabLayer = {}
    self.v_heroInfo = heroInfo
    self:tabChange(1)
    self:registerTouchFuncs()
    return true
end

function QuickEquipmentDetailView:onEnter()
    if self.v_heroInfo.type == 1 then      --英雄    
        self.ui.m_titleTxt:setString(getLang(self.v_heroInfo.hero.name))
    else  -- 领主
        local m_info = GlobalData:call("shared"):getProperty("playerInfo")
        self.ui.m_titleTxt:setString(m_info:getProperty("name"))
    end

    if CCCommonUtilsForLua:isFunOpenByKey("New_user_onekey_reload_switch") then
        registerScriptObserver(self, self.refreshView, "QuickEquipment_saveData")
    end
    registerScriptObserver(self, self.refreshView, "quikcEquipSaveInfo_CB")
end

function QuickEquipmentDetailView:onExit()
    if CCCommonUtilsForLua:isFunOpenByKey("New_user_onekey_reload_switch") then
        CCSafeNotificationCenter:unregisterScriptObserver(self, "QuickEquipment_saveData")
    end
    CCSafeNotificationCenter:unregisterScriptObserver(self, "quikcEquipSaveInfo_CB")
end

function QuickEquipmentDetailView:onTouchBegan(x, y)
    return true
end

function QuickEquipmentDetailView:onTouchMoved(x, y)

end

function QuickEquipmentDetailView:onTouchEnded(x, y)

end

-- 保存
function QuickEquipmentDetailView:onClickStore()
    if self.v_tabLayer[self.v_curIndex] and self.v_tabLayer[self.v_curIndex].saveData then
        self.v_tabLayer[self.v_curIndex]:saveData()
    end
end

-- 重置
function QuickEquipmentDetailView:onClickReset()
    if self.v_tabLayer[self.v_curIndex] and self.v_tabLayer[self.v_curIndex].reset then
        self.v_tabLayer[self.v_curIndex]:reset()
    end
end

-- 装备
function QuickEquipmentDetailView:onClickBtn1()
    self:tabChange(1)
end

-- 天赋
function QuickEquipmentDetailView:onClickBtn2()
    self:tabChange(2)
end

-- 龙韵石
function QuickEquipmentDetailView:onClickBtn3()
    self:tabChange(3)
end

-- 驻守龙
function QuickEquipmentDetailView:onClickBtn4()
    self:tabChange(4)
end

-- 阵法
function QuickEquipmentDetailView:onClickBtn5()
    if not CCCommonUtilsForLua:isFunOpenByKey("new_onekey_change_array_on") or not CCCommonUtilsForLua:isFunOpenByKey("aormation") then
        LuaController:flyHint("", "", getLang("146313"))    --146313=功能暂未开放，敬请期待！
        return
    end
    self:tabChange(5)
end

function QuickEquipmentDetailView:refreshView(  )
    --领主装备缺失提示信息SettingListPlayerId
    local equipLackTbl = QuickEquipmentController.getInstance():getEquipLackTbl()
    local curIndex = QuickEquipmentController.getInstance().m_curIndex
    for i=1,6 do
        self.ui.node_generalTitle:getChildByTag(i):setVisible(false)
    end
    dump(equipLackTbl[curIndex], "equipLackTbl[curIndex]")
    if equipLackTbl[curIndex] and equipLackTbl[curIndex].generalLackEquipNum and equipLackTbl[curIndex].crystalLackNum then
        local showNum1 = tonumber(equipLackTbl[curIndex].generalLackEquipNum)
        local showNum2 = tonumber(equipLackTbl[curIndex].crystalLackNum)
        local showNum3 = tonumber(equipLackTbl[curIndex].dragonLackNum)

        if showNum1 > 0 then
            self.ui.node_generalTitle:getChildByTag(1):setVisible(true)
            self.ui.node_generalTitle:getChildByTag(3):setVisible(true)
            self.ui.node_generalTitle:getChildByTag(3):setString(showNum1)
        end
        if showNum2 > 0 then
            self.ui.node_generalTitle:getChildByTag(2):setVisible(true)
            self.ui.node_generalTitle:getChildByTag(4):setVisible(true)
            self.ui.node_generalTitle:getChildByTag(4):setString(showNum2)
        end
        if showNum3 > 0 and QuickEquipmentController.getInstance():getUserOneKeyChangeSetting() then
            self.ui.node_generalTitle:getChildByTag(5):setVisible(true)
            self.ui.node_generalTitle:getChildByTag(6):setVisible(true)
            self.ui.node_generalTitle:getChildByTag(6):setString(showNum3)
        end
    end
end

function QuickEquipmentDetailView:tabChange(index)
    if index < 1 or index > 5 then
        return
    end

    local function confirmFunc()
        local curLayer = self.v_tabLayer[self.v_curIndex]
        if curLayer then
            curLayer:saveData()
        end

        self.v_curIndex = index
        for i = 1, 5 do 
            if i == index then
                -- 选中页面
                if not self.v_tabLayer[index] then
                    local viewFiles = CCCommonUtilsForLua:isFunOpenByKey("onekey_talent_v2") and layerViewLua_v2 or layerViewLua
                    local view = Drequire(viewFiles[index]):create({
                        viewSize = self.ui.m_layerNode:getContentSize(),
                        heroInfo = self.v_heroInfo,
                        saveBtn = self.ui.m_btn_store,
                    })
                    self.v_tabLayer[index] = view
                    self.ui.m_layerNode:addChild(view)
                end
                self.v_tabLayer[index]:setVisible(true)
                self.v_tabLayer[index]:onShow()

                self.ui["m_btnTab_"..i]:setEnabled(false)
            else
                self.ui["m_btnTab_"..i]:setEnabled(true)
                if self.v_tabLayer[i] then
                    self.v_tabLayer[i]:setVisible(false)
                end
            end
        end
    end

    local function noFunc()
        self.v_curIndex = index
        for i = 1, 3 do 
            if i == index then
                -- 选中页面
                if not self.v_tabLayer[index] then
                    local viewFiles = CCCommonUtilsForLua:isFunOpenByKey("onekey_talent_v2") and layerViewLua_v2 or layerViewLua
                    local view = Drequire(viewFiles[index]):create({
                        viewSize = self.ui.m_layerNode:getContentSize(),
                        heroInfo = self.v_heroInfo,
                        saveBtn = self.ui.m_btn_store,
                    })
                    self.v_tabLayer[index] = view
                    self.ui.m_layerNode:addChild(view)
                end
                self.v_tabLayer[index]:setVisible(true)
                self.v_tabLayer[index]:onShow()

                self.ui["m_btnTab_"..i]:setEnabled(false)
            else
                self.ui["m_btnTab_"..i]:setEnabled(true)
                if self.v_tabLayer[i] then
                    self.v_tabLayer[i]:setVisible(false)
                end
            end
        end
    end
    
    if self.v_curIndex then
        local curLayer = self.v_tabLayer[self.v_curIndex]
        if curLayer and curLayer:checkChanged() == true then
            --173112=您即将离开该界面，是否保存对该页面的修改？
            local view = YesNoDialog:show(getLang("173112"), confirmFunc, 0, false, noFunc)
            YesNoDialog:showCancelButton(view)
            return
        end
    end

    confirmFunc()
end

function QuickEquipmentDetailView:onClickBackBtn()
    local function confirmFunc()
        local curLayer = self.v_tabLayer[self.v_curIndex]
        if curLayer then
            curLayer:saveData()
        end
        PopupViewController:call("goBackPopupView")
    end

    local function noFunc()
        PopupViewController:call("goBackPopupView")
    end
    if self.v_curIndex then
        local curLayer = self.v_tabLayer[self.v_curIndex]
        if curLayer and curLayer:checkChanged() then
            --173112=您即将离开该界面，是否保存对该页面的修改？
            local view = YesNoDialog:show(getLang("173112"), confirmFunc, 0, false, noFunc)
            YesNoDialog:showCancelButton(view)
            return
        end
    end

    confirmFunc()
end

return QuickEquipmentDetailView