--[[ 
    装备宝石：镶嵌界面
    2019.11.14   Awen
 ]]
local EquipmentGemInlayNewView = class("EquipmentGemInlayNewView", function() return PopupBaseView:create() end)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()
EquipmentGemInlayNewView.__index = EquipmentGemInlayNewView

function EquipmentGemInlayNewView.create(uuid)
    CCLoadSprite:call("loadDynamicResourceByName", "EquipmentGem_face")
    CCLoadSprite:call("loadDynamicResourceByName", "EquipmentGemUI_face")
    local view = EquipmentGemInlayNewView.new()
    Drequire("game.equipment.gem.EquipmentGemInlayNewView_ui"):create(view, 0)
    if view:initView(uuid) then
        return view
    end
end

function EquipmentGemInlayNewView:onEnter()
    self:setTitleName(getLang("221265"))    --221265=镶嵌
    registerScriptObserver(self, self.cellSelect, "EquipmentGemInlayNewViewCell:Selcet")
    registerScriptObserver(self, self.onGemChange, "EquipmentGemInlayView:refresh")
    registerScriptObserver(self, self.refreshGemLevel, "EquipmentGemUpgradeView:refresh")
end

function EquipmentGemInlayNewView:onExit()
    unregisterScriptObserver(self, "EquipmentGemInlayNewViewCell:Selcet")
    unregisterScriptObserver(self, "EquipmentGemInlayView:refresh")
    unregisterScriptObserver(self, "EquipmentGemUpgradeView:refresh")
end

function EquipmentGemInlayNewView:initView(uuid)

    self:setGemSelect()
    self:setLayout()

    self:initEquipment(uuid)
    self:initEquipmentGem()
    self:initSearch()
    self:setCurrentEquipment(self.m_data.sit + 1)

    local function onTouch(eventType, x, y)  
        if eventType == "began" then
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:registerScriptTouchHandler(onTouch)
    
    return true
end

function EquipmentGemInlayNewView:onTouchBegan(x, y)
    if not self.ui.m_inlayNode:isVisible() then
        return true
    end
    if not touchInside(self.ui.m_inlayNodeBg1, x, y) and not touchInside(self.ui.m_inlayNodeBg2, x, y) then
        self:onCloseInlayNode()
        return true
    end
    return true
end
function EquipmentGemInlayNewView:onTouchMoved(x, y)
end
function EquipmentGemInlayNewView:onTouchEnded(x, y)
end

function EquipmentGemInlayNewView:setLayout()
    local winSize = cc.Director:getInstance():getIFWinSize()
    if winSize.height < 1250 then
        local y = self.ui.m_searchNode:getPositionY()
        self.ui.m_searchNode:setPositionY(y + 510)
    end
    for i=1,4 do
        local y = self.ui.m_inlayNodeBg1:getPositionY()
        local bgSize = self.ui.m_inlayNodeBg1:getContentSize()
        local newSize = cc.size(bgSize.width, y-50)
        self.ui["m_inlayNodeBg"..i]:setPreferredSize(newSize)
    end
    local y = self.ui.m_btnHideInlayNode:getPositionY() + 60
    local y2 = self.ui.m_listNodeUp:getPositionY()
    local size = self.ui.m_nodeList:getContentSize()
    self.ui.m_nodeList:setPositionY(y)
    self.ui.m_nodeList:setContentSize(cc.size(size.width, y2 - y))
    local size2 = self.ui.m_nodeList:getContentSize()
    self.ui.m_lbNoGems:setPosition(cc.p(size2.width/2, size2.height/2))
    self.ui.m_nodeListBg:setContentSize(self.ui.m_nodeList:getContentSize())
end

function EquipmentGemInlayNewView:initEquipment(uuid)
    self.m_data = EquipmentGemController:getEquipmentList(uuid)
    local center = nil
    local set_center = false
    local count = 0
    local index = 0
    for i=1,6 do
        local v = self.m_data.equipment[i]
        if v then
            local info = v.info
            local _quality = info:call("getColor")
            local _iconBgName = CCCommonUtilsForLua:call("getToolBgByColor", _quality)
            local _iconBg = CCLoadSprite:createSprite(_iconBgName)
            CCCommonUtilsForLua:call('setSpriteMaxSize', _iconBg, 85, true)
            self.ui["m_nodeIcon"..i]:addChild(_iconBg)

            local _iconName = CCCommonUtilsForLua:call("getIcon", tostring(info:call("getEquipId")))
            local _icon = CCLoadSprite:createSprite(_iconName)
            CCCommonUtilsForLua:call('setSpriteMaxSize', _icon, 85, true)
            self.ui["m_nodeIcon"..i]:addChild(_icon)
            center = self.ui["m_pEquipmentNode"..i]
            count = count + 1 
            index = i
        end
    end
    if count == 1 then
        for i=1,6 do
            if i ~= index then
                self.ui["m_pEquipmentNode"..i]:setVisible(false)
            end
        end
        center:setPositionX(320)
        for i=1,2 do
            self.ui["m_spTopBg"..i]:setSpriteFrame(CCLoadSprite:call("getSF", "xinbaoshi_zhuangbeiBG2.png"))
        end
    end
end

function EquipmentGemInlayNewView:initEquipmentGem()
    self.m_allGemData = {}
    for i=1,6 do
        local _data = self:refreshEquipmentGemData(i)
        if _data then
            self.m_allGemData[i] = _data
        end
    end
    self:refreshGemSuit()
end

function EquipmentGemInlayNewView:refreshEquipmentGemData(index)
    local data = self.m_data.equipment[index]
    if data then
        return EquipmentGemController:getEquipmentGem(data.uuid, data.info)
    end
end

function EquipmentGemInlayNewView:refreshGemSuit(set)
    if not CCCommonUtilsForLua:isFunOpenByKey("gem_suit") then
        return
    end
    self.ui.m_nodeSuit:setVisible(true)
    if not self.m_suitSize then
        self.m_suitSize = {
            size = self.ui.m_nodeSuit:getContentSize(),
            x = self.ui.m_nodeSuit:getPositionX()
        }
    end

    self.m_gemSuit = EquipmentGemController:getEquipmentGemSuit(self.m_allGemData)
    local size = cc.size(self.m_suitSize.size.width, self.m_suitSize.size.height)
    if #self.m_gemSuit < 4 then
        size.width = size.width * (#self.m_gemSuit / 4)
    end
    self.ui.m_nodeSuit:setContentSize(size)
    self.ui.m_btnOpenSuit:setContentSize(size)

    if not self.m_tableView then
        self:initSuitTableView()    
    end
    self.m_tableView:setViewSize(self.ui.m_nodeSuit:getContentSize())
    self.m_tableView:reloadData()
end

function EquipmentGemInlayNewView:initSuitTableView()
    local func1 = function (tab, idx)
        return 108, 98
    end

    local func2 = function (tab, idx)
        idx = idx + 1
        if idx > #self.m_gemSuit then
            return nil
        end

        local data = self.m_gemSuit[idx]

        local cell = tab:dequeueCell()
        if cell ~= nil then
            cell:setData(data, idx)
        else
            cell = Drequire("game.equipment.gem.EquipmentGemInlaySuitCell"):create(data, idx)
        end

        return cell
    end

    local func3 = function (tab, idx)
        return #self.m_gemSuit
    end

    self.m_tableView = cc.TableView:create(self.ui.m_nodeSuit:getContentSize())
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(func1, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(func2, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(func3, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_nodeSuit:addChild(self.m_tableView) 
end

function EquipmentGemInlayNewView:setCurrentEquipment(index)
    if not self.m_data.equipment[index] then
        return
    end
    if self.m_currentEquip and self.m_currentEquip.index == index then
        return
    end

    self:onCloseInlayNode()
    self.m_currentEquip = {
        data = self.m_data.equipment[index], 
        index = index
    }
    -- self:refreshGem(self.m_currentEquip, self.m_allGemData[self.m_currentEquip.index])
    self:refreshGem(self.m_currentEquip)
    self.ui.m_selectSpr:setPositionX(self.ui["m_pEquipmentNode"..index]:getPositionX())
end

function EquipmentGemInlayNewView:refreshGemLevel()
    local array = self.m_allGemData[self.m_currentEquip.index]
    for i=1,3 do
        local temp = array[i]
        if temp.gem then
            local nameId = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "gem", tostring(temp.gem.id), "name"))
            local _level = tonumber(temp.gem.level) or 1
            nameId = nameId .. string.format(" Lv.%d", _level)
            self.ui["m_labelGemVName" .. i]:setString(nameId)
            self.ui["m_lbBigLevel" .. i]:setString(string.format(" Lv.%d", _level))
            self.ui["m_nodeUpgrade"..i]:setVisible(atoi(temp.gem.level) < temp.gem.max_lv)
            local effectString, _ = EquipmentGemController:getGemEffectValue(temp.gem, true)
            self.ui["m_labelGemEffectV" .. i]:setString(effectString)
        end
    end
end

function EquipmentGemInlayNewView:refreshGem(data, array)
    if not array then
        array = self:refreshEquipmentGemData(data.index)
        self.m_allGemData[data.index] = array
        -- data.data = array
        self:refreshGemSuit()
    end

    for i=1,3 do
        self.ui["m_gemNode"..i]:removeAllChildren()
        self.ui["m_gemValueNode" .. i]:removeAllChildren()
        local temp = array[i]
        if temp.gem then
            local _icon = CCLoadSprite:createSprite(string.format("%s.png", temp.gem.icon))
            self.ui["m_gemNode"..i]:addChild(_icon)
            local bgPath = CCCommonUtilsForLua:call("getToolCircleBgByColor", atoi(temp.gem.color))
            local bg = CCLoadSprite:call("createSprite", bgPath)
            CCCommonUtilsForLua:call('setSpriteMaxSize', bg, 100, true)
            self.ui["m_gemNode"..i]:addChild(bg, -1)

            EquipmentGemController:addGemIcon(temp.gem, self.ui["m_gemValueNode" .. i], self.ui["m_labelGemVName" .. i], self.ui["m_labelGemEffect" .. i])
            self.ui["m_gemValueNode" .. i]:removeAllChildren()
            _icon = CCLoadSprite:createSprite(string.format("%s.png", temp.gem.icon))
            _icon:setScale(0.5)
            self.ui["m_gemValueNode"..i]:addChild(_icon)
            bg = CCLoadSprite:call("createSprite", bgPath)
            CCCommonUtilsForLua:call('setSpriteMaxSize', bg, 53, true)
            self.ui["m_gemValueNode"..i]:addChild(bg, -1)

            self.ui["m_gemNodeName"..i]:setVisible(true)
            self.ui["m_lbBigName" .. i]:setString(self.ui["m_labelGemVName" .. i]:getString())
            self.ui["m_lbBigLevel" .. i]:setString(self.ui["m_labelGemEffect" .. i]:getString())
            self.ui["m_lbBigName" .. i]:setColor(self.ui["m_labelGemVName" .. i]:getColor())

            self.ui["m_labelGemVName" .. i]:setString(self.ui["m_labelGemVName" .. i]:getString().." "..self.ui["m_labelGemEffect" .. i]:getString())

            self.ui["m_labelGemEffect" .. i]:setColor(cc.c3b(193, 167, 124))
            self.ui["m_labelGemEffect" .. i]:setString(getLang(temp.gem.effect_dialog))
            local effectString, _ = EquipmentGemController:getGemEffectValue(temp.gem, true)
            self.ui["m_labelGemEffectV" .. i]:setString(effectString)

            self.ui["m_nodeUpgrade"..i]:setVisible(atoi(temp.gem.level) < temp.gem.max_lv)
            -- self.ui["m_betterSp" .. i]:setVisible(EquipmentGemController:isBetterGemExist(temp.gem, temp.site))
        else
            self.ui["m_labelGemVName" .. i]:setColor(cc.c3b(137, 137, 137))
            self.ui["m_labelGemVName" .. i]:setString(getLang("221269"))
            self.ui["m_labelGemEffect" .. i]:setString("")
            self.ui["m_labelGemEffectV" .. i]:setString("")

            self.ui["m_gemNodeName"..i]:setVisible(false)
            self.ui["m_nodeUpgrade"..i]:setVisible(false)
            self.ui["m_betterSp" .. i]:setVisible(false)
        end

        if temp.hole <= 0 then
            self.ui["m_spLock" .. i]:setSpriteFrame(CCLoadSprite:call("loadResource", "ICON_suo01.png"))
            self.ui["m_spLockSmall" .. i]:setSpriteFrame(CCLoadSprite:call("loadResource", "ICON_suo01.png"))
            self.ui["m_labelGemVName" .. i]:setString(getLang("221270"))
        else
            self.ui["m_spLock" .. i]:setSpriteFrame(CCLoadSprite:call("loadResource", "Common666_lingzhuzhuangbei_jiahao.png"))
            self.ui["m_spLockSmall" .. i]:setSpriteFrame(CCLoadSprite:call("loadResource", "Common666_lingzhuzhuangbei_jiahao.png"))
        end
    end

    self.m_currentGems = array
    if self.m_selectGem then
        self:checkInlayBtn(self.m_selectGem, self.m_currentGems, true)
        for i, v in ipairs(self.m_cellArray) do
            v:updateOwner()
        end
    end
end

function EquipmentGemInlayNewView:checkInlayBtn(select, array, refresh)
    local canDischarge = false
    if select then
        for i2, v2 in pairs(array) do
            if v2.gem and v2.gem.uuid == select.uuid and i2 == self.v_data.pos then
                canDischarge = true
                break
            end
        end
    end

    local canInlay = false
    if select and atoi(select.pos) == 0 then
        canInlay = true
    end
    self:setInlayBtn(canDischarge, canInlay)

    if refresh then
        self:clearLbGain()
    end
    if canInlay then
        self:setLbGainValue(2, select)
    else
        -- self:setLbGainValue(1, select)
        self:clearLbGainByIndex(2)
    end

    if canDischarge then
        self:setLbGainValue(1, select)
        select.extra.canDischarge = true
    end
    for i, v in ipairs(self.m_cellArray) do
        v:refreshDischarge()
    end

end

function EquipmentGemInlayNewView:setInlayBtn(canDischarge, canInlay)
    self.ui.m_dischargeBtn:setVisible(canDischarge)
    self.ui.m_inlayBtn:setVisible(not canDischarge)
end

function EquipmentGemInlayNewView:clearLbGain()
    for i=1,2 do
        self.ui["m_lbGain" .. i]:setString("—")
        self.ui["m_lbGainV" .. i]:setString("")
    end
end

function EquipmentGemInlayNewView:clearLbGainByIndex(index)
    self.ui["m_lbGain" .. index]:setString("")
    self.ui["m_lbGainV" .. index]:setString("")
end

function EquipmentGemInlayNewView:setLbGainValue(index, data)
    self.ui["m_lbGain" .. index]:setString(getLang(data.effect_dialog))
    local effectString, _ = EquipmentGemController:getGemEffectValue(data, true)
    self.ui["m_lbGainV" .. index]:setString(effectString)
end

function EquipmentGemInlayNewView:showInlayNodeByIndex(index)
    if self.m_gemIndex == index and self.ui.m_inlayNode:isVisible() then
        return
    end
    self.m_gemIndex = index
    self:setGemSelect()

    local data = self.m_currentGems[index]
    if data.hole > 0 then
        self.ui.m_valueNode:setVisible(false)
        self:setSelectGemTableView({equipUuid=self.m_currentEquip.data.uuid, pos=index}, data)
        self.ui.m_inlayNode:setVisible(true)
    elseif data.hole <= 0 then
        if FunOpenController:isUnlock("fun_equipHole", true) then
            if isCrossServerNow() then
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("50005022"))    --50005022=跨服期间禁止装备打孔
                return
            end
            local view = Drequire("game.equipment.gem.EquipmentGemInlayNewHoleView"):create(data)
            PopupViewController:addPopupView(view)
            self:onCloseInlayNode()
        end
    end
end

function EquipmentGemInlayNewView:setSelectGemTableView(data, gemData)
    self:setGemSelect(data.pos)

    self:resetSearchNode()

    self:createSelectGemTableView()

    self:setInlayBtn(false, false)

    self:clearLbGain()
    if gemData.gem then
        self:setLbGainValue(1, gemData.gem)
    end

    self.v_data = data
    self.m_totalGemData = self:search(gemData)
    self.m_gemData = self:copyTotalGemData()
    self:setFirstGem(self.m_gemData)
    
    
    self.m_mallTableView:reloadData()
    self.ui.m_lbNoGems:setVisible(#self.m_gemData == 0)
 
    self:refreshSelectGem(self.m_gemData[1])
     
   
end


function EquipmentGemInlayNewView:sortGemData(arr)
    -- 缓存英雄地图，避免重复查询
    if not self.heroMap then
        self.heroMap = {}
    end
    
    -- 获取装备UUID，处理nil情况
    local getEquipUuid = function(obj)
        return obj.equipUuid or ""
    end
    
    -- 条件1：按装备UUID存在性排序
    local condition1 = function(a, b)
        local uuidA = getEquipUuid(a)
        local uuidB = getEquipUuid(b)
        
        if uuidA == "" and uuidB ~= "" then
            return true  -- uuidA为空时排在前面
        elseif uuidA ~= "" and uuidB == "" then
            return false  -- uuidB为空时排在后面
        end
        -- 两者都有或都无时，进入下一层条件
        return nil
    end
    
    -- 条件2：按宝石ID、品质等级、等级排序
    local condition2 = function(a, b)
        local idA = tonumber(a.id) or 0
        local idB = tonumber(b.id) or 0
        
        if idA ~= idB then
            return idA > idB  -- ID大的优先
        end
        
        local qualityA = tonumber(a.quality) or 0
        local qualityB = tonumber(b.quality) or 0
        
        if qualityA ~= qualityB then
            return qualityA > qualityB  -- 品质等级高的优先
        end
        
        local levelA = tonumber(a.level) or 0
        local levelB = tonumber(b.level) or 0
        
        return levelA > levelB  -- 等级高的优先
    end
    
    -- 条件3：检查装备是否在英雄身上
    local condition3 = function(a, b)
        local uuidA = getEquipUuid(a)
        local uuidB = getEquipUuid(b)
        
        -- 缓存装备信息查询
        local _einfo1 = self.heroMap[uuidA]
        if not _einfo1 then
            _einfo1 = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", uuidA)
            self.heroMap[uuidA] = _einfo1
        end
        
        local _einfo2 = self.heroMap[uuidB]
        if not _einfo2 then
            _einfo2 = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", uuidB)
            self.heroMap[uuidB] = _einfo2
        end
        
        -- 处理查询失败的情况
        local isOnA = _einfo1 and _einfo1:call("getBeOn") or false
        local isOnB = _einfo2 and _einfo2:call("getBeOn") or false
        
        if isOnA and isOnB then
            return nil  -- 都装备了，进入下一层条件
        elseif isOnA then
            return true  -- a装备了，排在前面
        elseif isOnB then
            return false  -- b装备了，a排在后面
        end
        -- 都没装备，进入下一层条件
        return nil
    end
    
    -- 条件4：按英雄等级和ID排序
    local condition4 = function(a, b)
        local uuidA = getEquipUuid(a)
        local uuidB = getEquipUuid(b)
        
        local _einfo1 = self.heroMap[uuidA] or EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", uuidA)
        local _einfo2 = self.heroMap[uuidB] or EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", uuidB)
        
        local heroId1 = _einfo1 and _einfo1:call("getHeroId") or ""
        local heroId2 = _einfo2 and _einfo2:call("getHeroId") or ""
        
        if heroId1 == "" and heroId2 ~= "" then
            return true  -- heroId1为空排在前面
        elseif heroId1 ~= "" and heroId2 == "" then
            return false  -- heroId2为空排在后面
        elseif heroId1 ~= "" and heroId2 ~= "" then
            if heroId1 == heroId2 then
                return condition2(a, b)  -- 同一英雄，按宝石属性排序
            else
                -- 获取英雄信息并缓存
                local hero1 = HeroManager.getHeroInfoById(heroId1)
                local hero2 = HeroManager.getHeroInfoById(heroId2)
                
                -- 处理英雄信息不存在的情况
                local level1 = tonumber(hero1 and hero1.level) or 0
                local level2 = tonumber(hero2 and hero2.level) or 0
                
                if level1 ~= level2 then
                    return level2 < level1  -- 英雄等级低的排在前面
                end
                
                local id1 = tonumber(hero1 and hero1.id) or 0
                local id2 = tonumber(hero2 and hero2.id) or 0
                return id1 > id2  -- 英雄ID小的排在前面
            end
        end
        -- 都无英雄ID，按宝石属性排序
        return condition2(a, b)
    end
    
    -- 主比较函数
    local compare = function(a, b)
        -- 条件1：UUID存在性
        local result = condition1(a, b)
        if result ~= nil then
            return result
        end
        
        -- 条件3：装备是否在英雄身上
        result = condition3(a, b)
        if result ~= nil then
            return result
        end
        
        -- 条件4：英雄等级和ID
        result = condition4(a, b)
        if result ~= nil then
            return result
        end
        
        -- 最终条件：宝石属性
        return condition2(a, b)
    end
    
    -- 执行排序
    if CCCommonUtilsForLua:isFunOpenByKey("new_gem_sort") then
        table.sort(arr, compare)
    end
end

function EquipmentGemInlayNewView:refreshSelectGem(gem)
    self.m_selectGem = gem
    

    if  self.m_selectGem == nil  then 
        self.ui.m_inlayBtn:setEnabled(false )
        return 
    end 

    for i, v in ipairs(self.m_gemData) do
        v.extra.isSelect = false
        v.extra.canDischarge = false
    end

    for i, v in ipairs(self.m_cellArray) do
        v:setDischarge(false)
        if self.m_selectGem and v.data == self.m_selectGem then
            v.data.extra.isSelect = true
            v:setSelect(true)
            self.m_currentCell = v
        else
            v.data.extra.isSelect = false
            v:setSelect(false)
        end
    end

    self:checkInlayBtn(self.m_selectGem, self.m_currentGems)
end

function EquipmentGemInlayNewView:createSelectGemTableView()
    if nil == self.m_mallTableView then
        local delegate = {}
        delegate.gridAtIndex              = function(tab, idx)  return self:gridAtIndex(tab, idx)           end
        delegate.numberOfCellsInTableView = function(tab)       return self:numberOfCellsInTableView(tab)   end
        delegate.numberOfGridsInCell      = function(tab)       return self:numberOfGridsInCell(tab)        end
        delegate.gridSizeForTable         = function(tab, idx)  return self:cellSizeForTable(tab, idx)      end
    
        self.m_mallTableView = require("game.utility.TableViewMultiCol").new(self.ui.m_nodeList:getContentSize())
        self.m_mallTableView:setDelegate(delegate)
        self.m_mallTableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_mallTableView:setVerticalFillOrder(kCCTableViewFillTopDown)
        self.m_mallTableView:setSwallowsTouches(true)
        self.m_mallTableView:setPosition(cc.p(0, 0))
        self.m_mallTableView:setAnchorPoint(cc.p(0, 0))
        self.ui.m_nodeList:addChild(self.m_mallTableView)
        self.m_cellArray = {}
    end
end

function EquipmentGemInlayNewView:setGemSelect(index)
    for i=1,3 do
        self.ui["m_spGemSelect"..i]:setVisible(false)
    end
    if index then
        self.ui["m_spGemSelect"..index]:setVisible(true)
    end
end

function EquipmentGemInlayNewView:cellSelect(dict)
    local data = dictToLuaTable(dict)
    for i, v in ipairs(self.m_cellArray) do
        if data.index ~= v.m_index then
            v.data.extra.isSelect = false
            v:setSelect(false)
        else
            self.m_currentCell = v
            self.m_selectGem = v.data
            self:checkInlayBtn(v.data, self.m_currentGems)
        end
    end
end

function EquipmentGemInlayNewView:onGemChange()
    self.m_selectGem = nil
    self:refreshGem(self.m_currentEquip)
    self:onCloseInlayNode()
end

function EquipmentGemInlayNewView:onClickGemBtn1()
    self:showInlayNodeByIndex(1)
end

function EquipmentGemInlayNewView:onClickGemBtn2()
    self:showInlayNodeByIndex(2)
end

function EquipmentGemInlayNewView:onClickGemBtn3()
    self:showInlayNodeByIndex(3)
end

function EquipmentGemInlayNewView:gridAtIndex(tab, idx)
    idx = idx + 1
    if idx > #self.m_gemData then
        return nil
    end

    local data = self.m_gemData[idx]

    local grid = tab:dequeueGrid()
    if grid ~= nil then
        grid:setData(data, idx)
    else
        grid = Drequire("game.equipment.gem.EquipmentGemInlayNewViewCell"):create(data, idx)
        table.insert(self.m_cellArray, grid)
    end

    return grid
end

function EquipmentGemInlayNewView:numberOfCellsInTableView(tab)
    return math.ceil(#self.m_gemData/5)
end

function EquipmentGemInlayNewView:numberOfGridsInCell( tab )
    return 5
end

function EquipmentGemInlayNewView:cellSizeForTable(tab, idx)
    return 155*0.77, 185*0.8
end

function EquipmentGemInlayNewView:onCloseInlayNode()
    self.ui.m_searchNode:setVisible(false)
    self:setGemSelect()
    self.ui.m_valueNode:setVisible(true)
    self.ui.m_inlayNode:setVisible(false)
end

function EquipmentGemInlayNewView:onClickInlay()
    require("game.equipment.gem.EquipmentGemCommand").reqInlay(self.m_selectGem.extra.equipUuid, self.m_selectGem.extra.pos, self.m_selectGem.uuid)
end

function EquipmentGemInlayNewView:onClickDischarge()
    require("game.equipment.gem.EquipmentGemCommand").reqTakeOff(self.m_selectGem.extra.equipUuid, self.m_selectGem.extra.pos, self.m_selectGem.uuid)
end

function EquipmentGemInlayNewView:onClickBtnUp1()
    EquipmentGemController:openUpgradeView(self.m_currentGems[1].gem)
end

function EquipmentGemInlayNewView:onClickBtnUp2()
    EquipmentGemController:openUpgradeView(self.m_currentGems[2].gem)
end

function EquipmentGemInlayNewView:onClickBtnUp3()
    EquipmentGemController:openUpgradeView(self.m_currentGems[3].gem)
end

function EquipmentGemInlayNewView:onClickBtnSuit()
    local view = Drequire("game.equipment.gem.EquipmentGemBonusView"):create(self.m_gemSuit)
    PopupViewController:addPopupView(view)
end

function EquipmentGemInlayNewView:onClickEquipment1()
    self:setCurrentEquipment(1)
end
function EquipmentGemInlayNewView:onClickEquipment2()
    self:setCurrentEquipment(2)
end
function EquipmentGemInlayNewView:onClickEquipment3()
    self:setCurrentEquipment(3)
end
function EquipmentGemInlayNewView:onClickEquipment4()
    self:setCurrentEquipment(4)
end
function EquipmentGemInlayNewView:onClickEquipment5()
    self:setCurrentEquipment(5)
end
function EquipmentGemInlayNewView:onClickEquipment6()
    self:setCurrentEquipment(6)
end

function EquipmentGemInlayNewView:initSearch()
    local FilterModelCtrl = Drequire("game.filter.OwnerFilter").FilterModelCtrl
    self.m_modelCtrl = FilterModelCtrl.new() 
    EquipmentGemController:setGemInlayNewViewFilterModel(self.m_modelCtrl)
    self.m_modelCtrl:setXmlMode("gem_select")

    local node = Drequire("game.filter.OwnerFilterNode"):create()
    self.m_searchNode = node
    self.ui.m_searchNode:addChild(node)
    self.ui.m_searchNode:setVisible(false)
    node:setOnClickConfirmCallback(function()
        self:onSearch()
    end)
    node:setOnClickBgCallback(function()
        self:onClickBtnGemFilter()
    end)
    node:refreshNode(self.m_modelCtrl:getModels(), self.m_modelCtrl)
end

function EquipmentGemInlayNewView:search(data)
    local temp = EquipmentGemController.Gems
    local _tempGems = self.m_modelCtrl:filter(temp)
    local array = {}
    for i, v in ipairs(self.m_currentGems) do
        if v.gem and i ~= self.v_data.pos and self:getGemType(v.gem) == "1" then
            local str = self:getTypeAndSubType(v.gem)
            table.insert(array, str)
        end
    end
    local new_array = {}
    for i,v in ipairs(_tempGems) do
        local str = self:getTypeAndSubType(v)
        local add = true
        for i2,v2 in ipairs(array) do
            if v2 == str then
                add = false
                break
            end
        end
        if add then
            table.insert(new_array, v)
        end
    end
    _tempGems = new_array
     
    --开关未打开时走老的排序
    if not CCCommonUtilsForLua:isFunOpenByKey("new_gem_sort") then 
         table.sort(_tempGems, function(a, b)
            local pos1 = atoi(a.pos)
            local pos2 = atoi(b.pos)
            if pos1 ~= pos2 then
                return pos1 < pos2
            end
            local aId = atoi(a.id)
            local bId = atoi(b.id)
            if aId ~= bId then
                return aId > bId
            end
            local aLevel = atoi(a.level)
            local bLevel = atoi(b.level)
            if aLevel ~= bLevel then
                return aLevel > bLevel
            else
                local aColor = atoi(a.color)
                local bColor = atoi(b.color)
                if aColor ~= bColor then
                    return aColor > bColor
                else
                    local aSubtype = atoi(a.subtype)
                    local bSubtype = atoi(b.subtype)
                    if aSubtype ~= bSubtype then
                        return aSubtype < bSubtype
                    else
                        return atoi(a.exp) > atoi(b.exp)
                    end
                end
            end
        end)
    end 

   

    for _,v in ipairs(_tempGems) do
        v.extra = {equipUuid=self.v_data.equipUuid, pos=self.v_data.pos, isInlay=self.isInlay}
    end

    -- if data then
    --     if EquipmentGemController:isBetterGemExist(data.gem, data.site) then
    --         local _queue = {}
    --         local _tempCnt = #_tempGems
    --         for index = _tempCnt, 1, -1 do
    --             local gem = _tempGems[index]
    --             if gem.effect == data.gem.effect and gem.color > data.gem.color then
    --                 gem.extra.recommend = true
    --             end
    --         end
    --     end
    -- end

    return _tempGems
end

function EquipmentGemInlayNewView:onClickBtnGemFilter()
    self.ui.m_searchNode:setVisible(not self.ui.m_searchNode:isVisible())
end

function EquipmentGemInlayNewView:onSearch()
    self.ui.m_searchNode:setVisible(false)
    if self.m_modelCtrl:isAll() then
        self.m_gemData = self:copyTotalGemData()
    else
        self.m_gemData = self.m_modelCtrl:filter(self.m_totalGemData)
    end
    self:setFirstGem(self.m_gemData)
    self.m_mallTableView:reloadData()
    self.ui.m_lbNoGems:setVisible(#self.m_gemData == 0)
    self:refreshSelectGem(self.m_gemData[1])
end

function EquipmentGemInlayNewView:setFirstGem(array)
    self.heroMap = {} 
    local gem = self.m_currentGems[self.m_gemIndex].gem
    if gem then
        for i, v in ipairs(array) do
            if v.uuid == gem.uuid then
                table.remove(array, i)
                break
            end
        end
        self:sortGemData(array)

        table.insert(array, 1, gem)
    else 
        self:sortGemData(array)
    end
end

function EquipmentGemInlayNewView:copyTotalGemData(array)
    local temp = {}
    for i, v in ipairs(self.m_totalGemData) do
        table.insert(temp, v)
    end
    return temp
end

function EquipmentGemInlayNewView:resetSearchNode()
    self.m_searchNode:setAllSelect(true)
    self.m_modelCtrl:setAll(true)
    local model = self.m_modelCtrl:getModelByTag(1)
    model:setValueSelect(self.m_currentEquip.index-1)
end

function EquipmentGemInlayNewView:onClickBg()
    self.ui.m_searchNode:setVisible(false)
end

function EquipmentGemInlayNewView:getTypeAndSubType(gem)
    local value = CCCommonUtilsForLua:call("getPropByIdGroup", "gem", gem.id, "type")
    local value2 = CCCommonUtilsForLua:call("getPropByIdGroup", "gem", gem.id, "subtype")
    return value.."_"..value2
end

function EquipmentGemInlayNewView:getGemType(gem)
    return CCCommonUtilsForLua:call("getPropByIdGroup", "gem", gem.id, "type")
end

return EquipmentGemInlayNewView