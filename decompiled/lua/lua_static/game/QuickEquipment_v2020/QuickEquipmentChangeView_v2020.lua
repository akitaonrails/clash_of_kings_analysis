--[[
    QuickEquipmentChangeView_v2020
    一键换装 - 设置详情主界面
]]
local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

local QuickEquipmentChangeView_v2020 = class("QuickEquipmentChangeView_v2020", PopupBaseView)
local CrownManager = require("game.crown.CrownManager")

function QuickEquipmentChangeView_v2020:create(heroInfo)
    local view = QuickEquipmentChangeView_v2020.new()
    Drequire("game.QuickEquipment_v2020.QuickEquipmentChangeView_v2020_ui"):create(view, 12)
    if view:initView(heroInfo) == false then
        return nil
    end
    return view
end

function QuickEquipmentChangeView_v2020:initView(heroInfo)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 500, true)

    registerNodeEventHandler(self)
    local size = self.ui.m_layerNode:getContentSize()

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn_reset, getLang("111732"))     --111732=重置
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn_store, getLang("115035"))     --115035=保存

    self.ui.node_heroTitleBg:setVisible(false)
    self.ui.node_generalTitle:setVisible(false)

    -- 判断是否英雄显示俩个 or 三个
    if heroInfo.type == 1 then      --英雄
        self.ui.m_titleTableView:setVisible(false)
        self.ui.node_generalTitle:setVisible(false)
        self.ui.node_heroTitleBg:setVisible(true)
        self.ui.txt_heroTitle:setString(getLang("190008"))
    else  -- 领主
        self.ui.m_titleTableView:setVisible(true)
        self.ui.node_heroTitleBg:setVisible(false)
        self.ui.node_generalTitle:setVisible(false)
        -- self:refreshView()
        self:initTab()
    end

    self.v_tabLayer = {}
    self.v_heroInfo = heroInfo

    self:initTab()
    self:tabChange(1)
    self:registerTouchFuncs()
    return true
end

function QuickEquipmentChangeView_v2020:initTab()
    if GlobalDataCtr.checkIsGreenServer() then
        -- 怀旧服
        self.m_layerViewLua = {
            -- 装备
            { type = 1, title = "190008", isOpen = true, clicked = true,  tableView = self.ui.m_titleTableView, onTabChange = function (index) self:tabChange(index) end, file = "game.QuickEquipment_v2020.QuickEquipmentEquipView_v2020" },
            -- -- 天赋
            -- { type = 2, title = "160112", isOpen = true, clicked = false, tableView = self.ui.m_titleTableView, onTabChange = function (index) self:tabChange(index) end, file = "game.QuickEquipment_v2020.QuickEquipmentDetailTalentView_v2020" },
            -- 龙语
            { type = 3, title = "160297", isOpen = true, clicked = false, tableView = self.ui.m_titleTableView, onTabChange = function (index) self:tabChange(index) end, file = "game.QuickEquipment_v2020.QuickEquipmentDetailKnightView_v2020" },

         
            -- -- 魔典
            -- { type = 6, title = "176404", isOpen = true, clicked = false, tableView = self.ui.m_titleTableView, onTabChange = function (index) self:tabChange(index) end, file = "game.QuickEquipment_v2020.QuickEquipmentDetailMagicView_v2020" },
            -- -- 奇迹
            -- { type = 7, title = "160000", isOpen = true, clicked = false, tableView = self.ui.m_titleTableView, onTabChange = function (index) self:tabChange(index) end, file = "game.QuickEquipment_v2020.QuickEquipmentDetailQijiView_v2020" },

          

        } 

        if CCCommonUtilsForLua:isFunOpenByKey("onSwitchDragonNostalgia") then  
           local  temp =     { type = 4, title = "550073", isOpen = true, clicked = false, tableView = self.ui.m_titleTableView, onTabChange = function (index) self:tabChange(index) end, file = "game.QuickEquipment_v2020.QuickEquipmentDetailDragonView_v2020_double" }
           table.insert(self.m_layerViewLua,temp)
        end 

    else 
 
        self.m_layerViewLua = {
            -- 装备
            { type = 1, title = "190008", isOpen = true, clicked = true,  tableView = self.ui.m_titleTableView, onTabChange = function (index) self:tabChange(index) end, file = "game.QuickEquipment_v2020.QuickEquipmentEquipView_v2020" },
            -- 天赋
            { type = 2, title = "160112", isOpen = true, clicked = false, tableView = self.ui.m_titleTableView, onTabChange = function (index) self:tabChange(index) end, file = "game.QuickEquipment_v2020.QuickEquipmentDetailTalentView_v2020" },
            -- 龙语
            { type = 3, title = "160297", isOpen = true, clicked = false, tableView = self.ui.m_titleTableView, onTabChange = function (index) self:tabChange(index) end, file = "game.QuickEquipment_v2020.QuickEquipmentDetailKnightView_v2020" },
            -- 驻守龙
            { type = 4, title = "550073", isOpen = true, clicked = false, tableView = self.ui.m_titleTableView, onTabChange = function (index) self:tabChange(index) end, file = "game.QuickEquipment_v2020.QuickEquipmentDetailDragonView_v2020" },
            -- 阵法
            { type = 5, title = "550071", isOpen = true, clicked = false, tableView = self.ui.m_titleTableView, onTabChange = function (index) self:tabChange(index) end, file = "game.QuickEquipment_v2020.QuickEquipmentDetailFormationView_v2020" },
            -- 魔典
            { type = 6, title = "176404", isOpen = true, clicked = false, tableView = self.ui.m_titleTableView, onTabChange = function (index) self:tabChange(index) end, file = "game.QuickEquipment_v2020.QuickEquipmentDetailMagicView_v2020" },
            -- 奇迹
            { type = 7, title = "160000", isOpen = true, clicked = false, tableView = self.ui.m_titleTableView, onTabChange = function (index) self:tabChange(index) end, file = "game.QuickEquipment_v2020.QuickEquipmentDetailQijiView_v2020" },
            -- 神器
            { 
                type = 8, 
                title = "5600026", 
                isOpen = true, 
                clicked = false, 
                tableView = self.ui.m_titleTableView, 
                onTabChange = function (index) self:tabChange(index) end, 
                file = self:getQuickCrownDetailFileName(),
                checkOpenFunc = function ()
                    if FunBuildController:call("getMainCityLv") < 15  then
                        CCCommonUtilsForLua:call("flyHint", "", getLang("5600191"))
                        return false
                    end
                    
                    local isInit = CrownManager.isInit
                    if CrownManager.crown_list == nil then -- not isInit
                        CCCommonUtilsForLua:call("flyHint", "", getLang("5600192"))
                        return false
                    end

                    return true
                end
            },
        }

        if CCCommonUtilsForLua:isFunOpenByKey("crown_key_load_effect") then -- 神器关闭开关
            table.remove(self.m_layerViewLua, 8)
        end

        if CCCommonUtilsForLua:isFunOpenByKey("formation_train_close_1") then
            table.remove(self.m_layerViewLua, 5)
        end

        --战技书， 这里的
        if CCCommonUtilsForLua:isFunOpenByKey("one_key_load_tactics_open") then  
           local  temp =   { type = 9, title = "361001", isOpen = true, clicked = false, tableView = self.ui.m_titleTableView, onTabChange = function (index) self:tabChange(index) end, file = "game.QuickEquipment_v2020.QuickEquipmentDetailBTBookView_v2020" }
           table.insert(self.m_layerViewLua,temp)
        end 
        
        if CCCommonUtilsForLua:isFunOpenByKey("double_dragon_garrison") then 
            self.m_layerViewLua[4].file = "game.QuickEquipment_v2020.QuickEquipmentDetailDragonView_v2020_double"
        end
        if CCCommonUtilsForLua:isFunOpenByKey("new_dragon_words") then 
            self.m_layerViewLua[3].file = "game.QuickEquipment_v2020.QuickEquipmentDetailKnightNewView_v2020"
        end
    end

    self.ui:setTableViewDataSource("m_titleTableView", self.m_layerViewLua)
end

function QuickEquipmentChangeView_v2020:onEnter()
    if self.v_heroInfo.type == 1 then      --英雄    
        self.ui.m_titleTxt:setString(getLang(self.v_heroInfo.hero.name))
    else  -- 领主
        local m_info = GlobalData:call("shared"):getProperty("playerInfo")
        self.ui.m_titleTxt:setString(m_info:getProperty("name"))
    end

    -- registerScriptObserver(self, self.refreshView, "QuickEquipment_saveData")
    registerScriptObserver(self, self.refreshView, "QuickEquipSetDataCmd_v2020:handleReceive")
end

function QuickEquipmentChangeView_v2020:onExit()
    -- CCSafeNotificationCenter:unregisterScriptObserver(self, "QuickEquipment_saveData")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "QuickEquipSetDataCmd_v2020:handleReceive")
end

function QuickEquipmentChangeView_v2020:onTouchBegan(x, y)
    return true
end

function QuickEquipmentChangeView_v2020:onTouchMoved(x, y)

end

function QuickEquipmentChangeView_v2020:onTouchEnded(x, y)

end

-- 保存
function QuickEquipmentChangeView_v2020:onClickStore()
    if self.v_tabLayer[self.v_curIndex] and self.v_tabLayer[self.v_curIndex].saveData then
        self.v_tabLayer[self.v_curIndex]:saveData()
    end
end

-- 重置
function QuickEquipmentChangeView_v2020:onClickReset()
    if self.v_tabLayer[self.v_curIndex] and self.v_tabLayer[self.v_curIndex].reset then
        self.v_tabLayer[self.v_curIndex]:reset()
    end
end

function QuickEquipmentChangeView_v2020:refreshView()
    --领主装备缺失提示信息SettingListPlayerId
    -- local equipLackTbl = QuickEquipmentController_v2020.getInstance():getEquipLackTbl()
    -- local curIndex = QuickEquipmentController_v2020.getInstance().m_curIndex
    -- for i=1,6 do
    --     self.ui.node_generalTitle:getChildByTag(i):setVisible(false)
    -- end

    -- if equipLackTbl[curIndex] and equipLackTbl[curIndex].generalLackEquipNum and equipLackTbl[curIndex].crystalLackNum then
    --     local showNum1 = tonumber(equipLackTbl[curIndex].generalLackEquipNum)
    --     local showNum2 = tonumber(equipLackTbl[curIndex].crystalLackNum)
    --     local showNum3 = tonumber(equipLackTbl[curIndex].dragonLackNum)

    --     if showNum1 > 0 then
    --         self.ui.node_generalTitle:getChildByTag(1):setVisible(true)
    --         self.ui.node_generalTitle:getChildByTag(3):setVisible(true)
    --         self.ui.node_generalTitle:getChildByTag(3):setString(showNum1)
    --     end
    --     if showNum2 > 0 then
    --         self.ui.node_generalTitle:getChildByTag(2):setVisible(true)
    --         self.ui.node_generalTitle:getChildByTag(4):setVisible(true)
    --         self.ui.node_generalTitle:getChildByTag(4):setString(showNum2)
    --     end
    --     if showNum3 > 0 then
    --         self.ui.node_generalTitle:getChildByTag(5):setVisible(true)
    --         self.ui.node_generalTitle:getChildByTag(6):setVisible(true)
    --         self.ui.node_generalTitle:getChildByTag(6):setString(showNum3)
    --     end
    -- end
end

function QuickEquipmentChangeView_v2020:tabChange(index)
    if index < 1 or index > #self.m_layerViewLua then
        return
    end

    local function getOffsetX(cellIndex, cellWidth, curOffset, viewWidth)
        -- cellWidth 单个cell的宽度
        -- curOffset 当前偏移量
        -- viewWidth 可视区域的宽度

        -- 当前元素相对于起点的Offset
        local curCellLeft = (cellIndex - 1) * cellWidth
        local curCellRight = cellIndex * cellWidth

        -- 当前视野范围相对于起点的Offset
        local viewLeft = math.abs(curOffset)
        local viewRight = viewLeft + viewWidth 

        if curCellRight > viewLeft and curCellLeft < viewLeft then
            -- 不完全在视野内，需要右移
            return curOffset + cellWidth
        elseif curCellRight > viewRight and curCellLeft < viewRight then
            -- 不完全在视野内，需要左移
            return curOffset - cellWidth
        else
            return nil
        end
    end

    local function confirmFunc()
        local curLayer = self.v_tabLayer[self.v_curIndex]
        if curLayer then
            curLayer:saveData()
        end

        self.v_curIndex = index
        for layerIndex, layerData in ipairs(self.m_layerViewLua) do
            layerData.clicked = layerIndex == index
            if layerIndex == index then
                -- 选中页面
                if not self.v_tabLayer[index] then
                    local view = Drequire(layerData.file):create({
                        viewSize = self.ui.m_layerNode:getContentSize(),
                        heroInfo = self.v_heroInfo,
                        saveBtn = self.ui.m_btn_store,
                    })
                    self.v_tabLayer[index] = view
                    self.ui.m_layerNode:addChild(view)
                end
                self.v_tabLayer[index]:setVisible(true)
                self.v_tabLayer[index]:onShow()
            else
                if self.v_tabLayer[layerIndex] then
                    self.v_tabLayer[layerIndex]:setVisible(false)
                end
            end
        end

        local offsetX = getOffsetX(index, 140, self.ui.m_titleTableView:getContentOffset().x, self.ui.m_titleTableView:getViewSize().width)
        if offsetX then
            offsetX = math.min(self.ui.m_titleTableView:maxContainerOffset().x, offsetX)
            offsetX = math.max(self.ui.m_titleTableView:minContainerOffset().x, offsetX)
            self.ui.m_titleTableView:setContentOffset(CCPoint(offsetX, 0))
        end
    end

    local function noFunc()
        self.v_curIndex = index
        for layerIndex, layerData in ipairs(self.m_layerViewLua) do
            layerData.clicked = layerIndex == index
            if layerIndex == index then
                -- 选中页面
                if not self.v_tabLayer[index] then
                    local view = Drequire(layerData.file):create({
                        viewSize = self.ui.m_layerNode:getContentSize(),
                        heroInfo = self.v_heroInfo,
                        saveBtn = self.ui.m_btn_store,
                    })
                    self.v_tabLayer[index] = view
                    self.ui.m_layerNode:addChild(view)
                end
                self.v_tabLayer[index]:setVisible(true)
                self.v_tabLayer[index]:onShow()
            else
                if self.v_tabLayer[layerIndex] then
                    self.v_tabLayer[layerIndex]:setVisible(false)
                end
            end
        end

        local offsetX = getOffsetX(index, 140, self.ui.m_titleTableView:getContentOffset().x, self.ui.m_titleTableView:getViewSize().width)
        if offsetX then
            offsetX = math.min(self.ui.m_titleTableView:maxContainerOffset().x, offsetX)
            offsetX = math.max(self.ui.m_titleTableView:minContainerOffset().x, offsetX)
            self.ui.m_titleTableView:setContentOffset(CCPoint(offsetX, 0))
        end
    end
    
    if self.v_curIndex then
        local curLayer = self.v_tabLayer[self.v_curIndex]
        if curLayer and curLayer:checkChanged() == true then
            --173112=您即将离开该界面，是否保存对该页面的修改？
            local view = YesNoDialog:show(getLang("173112"), confirmFunc, 0, false, noFunc)
            view:call("setEnforceShow", true)
            YesNoDialog:showCancelButton(view)
            return
        end
    end

    confirmFunc()
end

function QuickEquipmentChangeView_v2020:onClickBackBtn()
    local function confirmFunc()
        local curLayer = self.v_tabLayer[self.v_curIndex]
        if curLayer then
            curLayer:saveData()
        end
        PopupViewController:call("removePopupView", self)
        PopupViewController:call("goBackPopupView")
    end

    local function noFunc()
        PopupViewController:call("removePopupView", self)
        PopupViewController:call("goBackPopupView")
    end
    if self.v_curIndex then
        local curLayer = self.v_tabLayer[self.v_curIndex]
        if curLayer and curLayer:checkChanged() then
            --173112=您即将离开该界面，是否保存对该页面的修改？
            local view = YesNoDialog:show(getLang("173112"), confirmFunc, 0, false, noFunc)
            view:call("setEnforceShow", true)
            YesNoDialog:showCancelButton(view)
            return
        end
    end

    confirmFunc()
end

function QuickEquipmentChangeView_v2020:getQuickCrownDetailFileName()
    local str = "game.QuickEquipment_v2020.QuickEquipmentDetailCrownView_v2020"
    if CrownManager.isOpenDominion() then 
        str = "game.QuickEquipment_v2023.QuickEquipmentDetailCrownView_v2023"
    end
    return str
end

return QuickEquipmentChangeView_v2020