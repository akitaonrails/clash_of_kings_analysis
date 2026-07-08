--[[ 
    装备宝石：精炼
    @author: Awen
    @date: 2021-03-18
 ]]
local EquipmentGemRefineNewView = class("EquipmentGemRefineNewView", function() return PopupBaseView:create() end)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

local Goods_1 = "36007478" --宝石精华
local Goods_2 = "36007479" --宝石精华（碎片）
local Goods_3 = "36007480" --宝石粉尘
local COUNT_SITE    = 6
local COUNT_COLOR   = 5
local COUNT_TYPE    = 2

local SP_TITLE = {
    "baoshi_banner_fenjie.png",
    "baoshi_banner_jinglian.png",
    "baoshi_banner_shangdian.png"
}

function EquipmentGemRefineNewView.create()
    CCLoadSprite:call("loadDynamicResourceByName", "GemRefine_face")
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    local view = EquipmentGemRefineNewView.new()
    Drequire("game.equipment.gem.EquipmentGemRefineNewView_ui"):create(view, 5)
    if view:initView() == false then
        return nil
    end
    return view
end

function EquipmentGemRefineNewView:initView()
    registerTouchHandler(self)
    self.ui.m_nodeFilter:setVisible(false)
    self:initSearch()
    
    self.filterSite = {true, true, true, true, true, true}
    self.filterColor = {true, true, true, true, true}
    self.filterType = {true, true}

    local itemData1 = {type = 0, itemId = Goods_1}
    local itemData2 = {type = 0, itemId = Goods_2}
    local itemData3 = {type = 0, itemId = Goods_3}

    LibaoCommonFunc.createItemInfoShow(itemData1, self.ui.m_nodeGoods1, 40, nil, nil, nil, true)
    LibaoCommonFunc.createItemInfoShow(itemData2, self.ui.m_nodeGoods2, 40, nil, nil, nil, true)
    LibaoCommonFunc.createItemInfoShow(itemData3, self.ui.m_nodeGoods3, 40, nil, nil, nil, true)
    self.ui.m_nodeGoods1:getChildByTag(GOODS_BG_TAG):setVisible(false)
    self.ui.m_nodeGoods2:getChildByTag(GOODS_BG_TAG):setVisible(false)
    self.ui.m_nodeGoods3:getChildByTag(GOODS_BG_TAG):setVisible(false)

    -- 添加列表
    local delegate = {}
    delegate.gridAtIndex              = function(tab, idx)  return self:gridAtIndex(tab, idx)           end
    delegate.numberOfCellsInTableView = function(tab)       return self:numberOfCellsInTableView(tab)   end
    delegate.numberOfGridsInCell      = function(tab)       return self:numberOfGridsInCell(tab)        end
    delegate.gridSizeForTable         = function(tab, idx)  return self:cellSizeForTable(tab, idx)      end

    self.m_tableView = require("game.utility.TableViewMultiCol").new(self.ui.m_nodeList:getContentSize())
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(kCCTableViewFillTopDown)
    self.m_tableView:setSwallowsTouches(true)
    self.m_tableView:setPosition(cc.p(0, 0))
    self.m_tableView:setAnchorPoint(cc.p(0, 0))
    self.ui.m_nodeList:addChild(self.m_tableView)

    self.tempAdd1 = 0
    self.tempAdd2 = 0
    self.isAllHint = true
    self.isSelectAll = true
    self:refresh(1)
    self:refreshGoods()

    local winSize = cc.Director:getInstance():getIFWinSize()
    if winSize.height <= 1139 then
        local y = self.ui.m_nodeRefineInfo:getPositionY()
        self.ui.m_nodeRefineInfo:setPositionY(y + 60)
    end
    return true
end

function EquipmentGemRefineNewView:refresh(index)
    self.tabIndex = index
    self.ui.m_btnTab1:setEnabled(index ~= 1)
    self.ui.m_btnTab2:setEnabled(index ~= 2)
    self.ui.m_btnTab3:setEnabled(index ~= 3)

    self.ui.m_nodeTab1:setVisible(index == 1)
    self.ui.m_nodeTab2:setVisible(index == 2)
    self.ui.m_nodeTab3:setVisible(index == 3)

    CCCommonUtilsForLua:call('setButtonTitleColor', self.ui.m_btnTab1, index == 1 and ccc3(248, 241, 195) or ccc3(190, 192, 195))
    CCCommonUtilsForLua:call('setButtonTitleColor', self.ui.m_btnTab2, index == 2 and ccc3(248, 241, 195) or ccc3(190, 192, 195))
    CCCommonUtilsForLua:call('setButtonTitleColor', self.ui.m_btnTab3, index == 3 and ccc3(248, 241, 195) or ccc3(190, 192, 195))
    
    if index == 1 then
        self:refreshTab1()
    elseif index == 2 then
        self:refreshTab2()
    elseif index == 3 then
        self:refreshTab3()
    end
    self:setTitleSp(index)
end

function EquipmentGemRefineNewView:refreshTab1()
    self:resetRefine()
    local temp = EquipmentGemController.Gems
    self.gemData = self.m_modelCtrl:filter(temp)
    self:setGemDataSelect(true)
    local array = {}
    for i, v in ipairs(self.gemData) do
        table.insert(array, v)
    end
    self.m_totalGameData = array
    self.m_tableView:reloadData()
    self:checkButton()
end

function EquipmentGemRefineNewView:refreshTab2()
    if self.ui.m_nodeAnimRefine:getChildrenCount() == 0 then
        local fileUtils = cc.FileUtils:getInstance()
        local atlas = string.format("%sdresource/sk_GemRefine2_face.atlas", fileUtils:getWritablePath())
        local json = string.format("%sdresource/skinparticle/baoshijingliantx.json", fileUtils:getWritablePath())
        if fileUtils:isFileExist(atlas) and fileUtils:isFileExist(json) then
            self.refineSpine = IFSkeletonAnimation:call("create", json, atlas)
            if self.refineSpine then
                self.refineSpine:setAnimation(0, "ani1_loop", true)
                self.ui.m_nodeAnimRefine:addChild(self.refineSpine)
            end
        end

        local plistPath = string.format("%sdresource/skinparticle/ani1_loop_lizi.plist", fileUtils:getWritablePath())
        local particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            self.ui.m_nodeAnimRefine:addChild(particle)
        end
    end
    
    self.ui.m_nodeRefineTitle:setVisible(false)
    self.ui.m_nodeRefineResult:setVisible(false)
    local data = EquipmentGemController.DataRefine
    if data then
        self.ui.m_nodeRefineInfo:setVisible(false)
        if self.refineSpine then
            if data.refineSuccess == "1" then   -- 成功
                self.refineSpine:setAnimation(0, "ani2_success", false)
            else
                self.refineSpine:setAnimation(0, "ani3_lose", false)
            end

            self.ui.m_nodeTab2:stopAllActions()
            self.ui.m_nodeTab2:runAction(cc.Sequence:create(
                cc.DelayTime:create(1),
                cc.CallFunc:create(function()
                    self.refineResult = true
                    -- self:showRefineResult()
                    local view = Drequire("game.equipment.gem.EquipmentGemRefineResultDialog"):create(data)
                    PopupViewController:addPopupView(view)
                    
                    self:resetRefine()
                    self:update()
                end)
            ))
        end

    else
        if self.refineSpine then
            self.refineSpine:setAnimation(0, "ani1_loop", true)
        end
        self.ui.m_nodeRefineAnim:removeAllChildren()
        self.ui.m_nodeRefineGem:removeAllChildren()
        self.ui.m_nodeRefineInfo:setVisible(true)
        if string.isNilOrEmpty(self.refineGemId) then
            self.ui.m_labelRefineName:setString("")
            self.ui.m_labelRefineRate:setString("")
            self.ui.m_labelGoods4:setString("")
            self.ui.m_nodeGoods4:setVisible(false)
            self.ui.m_btnRefine:setEnabled(false)
            self.ui.m_layerLine:setVisible(false)
            self.ui.m_nodeCost1:setVisible(false)
            self.ui.m_nodeCost2:setVisible(false)
            self.ui.m_nodeCost3:setVisible(false)
        else
            local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","gem",self.refineGemId,"icon")
            local iconSpr = CCLoadSprite:createSprite(string.format("%s.png", iconName))
            CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, 80)
            self.ui.m_nodeRefineGem:addChild(iconSpr)
            -- 名称
            local nameId = CCCommonUtilsForLua:call("getPropByIdGroup","gem",self.refineGemId,"name")
            self.ui.m_labelRefineName:setString(getLang(nameId))
            -- 成功率
            self.ui.m_labelRefineRate:setString(getLang("52132221", self.refineRate))--52132221=成功率：{0}
            -- 道具图标
            self.ui.m_nodeGoods4:setVisible(true)
            if self.ui.m_nodeGoods4:getChildrenCount() == 0 then
                LibaoCommonFunc.createItemInfoShow({type = 0, itemId = Goods_1}, self.ui.m_nodeGoods4, 40, nil, nil, nil, true)
            end
            -- 道具数量
            self.ui.m_labelGoods4:setString(self.refineConsume)
            self.ui.m_btnRefine:setEnabled(true)
            self.costGoodsCount = self.refineConsume
            -- 消耗宝石
            if CCCommonUtilsForLua:isFunOpenByKey("gem_refine_by_gem") then
                self:resetRefineCost()
            end

            self:refreshEffect()
        end
    end
end

function EquipmentGemRefineNewView:refreshEffect()
    if isFunOpenByKey("gem_refine_effect") then
        -- 宝石精炼成功率加定值
        local effect6321 = CCCommonUtilsForLua:call("getEffectValueByNum", 6321)
        -- 宝石精炼成功率加百分比
        local effect6322 = CCCommonUtilsForLua:call("getEffectValueByNum", 6322)
        local base = atoi(self.refineRate)
        local effect = (base + effect6321 * 100) * (1 + effect6322 / 100)
        if self.gemCostEffect then
            effect = effect + self.gemCostEffect
        end
        if effect > base then
            local x = self.ui.m_labelRefineRate:getPositionX() + self.ui.m_labelRefineRate:getContentSize().width / 2 + 20
            self.ui.m_labelRefineRate2:setPositionX(x)
            self.ui.m_labelRefineRate2:setString(string.format("+%.1f%%", effect - base))
        else
            self.ui.m_labelRefineRate2:setString("")
        end

        -- 宝石精炼消耗减定值
        local effect6323 = CCCommonUtilsForLua:call("getEffectValueByNum", 6323)
        -- 宝石精炼消耗减百分比
        local effect6324 = CCCommonUtilsForLua:call("getEffectValueByNum", 6324)
        base = atoi(self.refineConsume)
        effect = math.floor((base + effect6323) * (1 - effect6324 / 100))
        if effect ~= base then
            local width = self.ui.m_labelGoods4:getContentSize().width
            self.ui.m_layerLine:setVisible(true)
            self.ui.m_layerLine:setContentSize(cc.size(width + 10, 3))

            x = self.ui.m_labelGoods4:getPositionX() + width + 20
            self.ui.m_labelGoods4_2:setPositionX(x)
            self.ui.m_labelGoods4_2:setString(effect)
            self.costGoodsCount = effect
        else
            self.ui.m_layerLine:setVisible(false)
            self.ui.m_labelGoods4_2:setString("")
        end
    else
        self.ui.m_layerLine:setVisible(false)
        self.ui.m_labelRefineRate2:setString("")
        self.ui.m_labelGoods4_2:setString("")
    end
end

function EquipmentGemRefineNewView:refreshTab3()
    self:resetRefine()
    if nil == self.m_mallTableView then
        local delegate = {}
        delegate.gridAtIndex              = function(tab, idx)  return self:mallGridAtIndex(tab, idx)           end
        delegate.numberOfCellsInTableView = function(tab)       return self:mallNumberOfCellsInTableView(tab)   end
        delegate.numberOfGridsInCell      = function(tab)       return self:mallNumberOfGridsInCell(tab)        end
        delegate.gridSizeForTable         = function(tab, idx)  return self:mallCellSizeForTable(tab, idx)      end
    
        self.m_mallTableView = require("game.utility.TableViewMultiCol").new(self.ui.m_nodeMall:getContentSize())
        self.m_mallTableView:setDelegate(delegate)
        self.m_mallTableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_mallTableView:setVerticalFillOrder(kCCTableViewFillTopDown)
        self.m_mallTableView:setSwallowsTouches(true)
        self.m_mallTableView:setPosition(cc.p(0, 0))
        self.m_mallTableView:setAnchorPoint(cc.p(0, 0))
        self.ui.m_nodeMall:addChild(self.m_mallTableView)
    end

    if nil == EquipmentGemController.MallGoods then
        EquipmentGemController:reqMallData()
        -- self.ui.m_btnRefresh:setVisible(false)
    else
        self.m_mallTableView:reloadData()
        -- self.ui.m_btnRefresh:setVisible(true)
        -- self.ui.m_labelRefreshPrice:setString(EquipmentGemController.MallNextCost)
    end
end

function EquipmentGemRefineNewView:refreshGoods()
    local tinfo = ToolController:call("getToolInfoForLua", atoi(Goods_1))
    local count = tinfo and tinfo:call("getCNT") or 0
    self.ui.m_labelGoods1:setString(count)

    tinfo = ToolController:call("getToolInfoForLua", atoi(Goods_2))
    count = tinfo and tinfo:call("getCNT") or 0
    self.ui.m_labelGoods2:setString(count)

    tinfo = ToolController:call("getToolInfoForLua", atoi(Goods_3))
    count = tinfo and tinfo:call("getCNT") or 0
    self.ui.m_labelGoods3:setString(count)
end

function EquipmentGemRefineNewView:showRefineResult()
    local data = EquipmentGemController.DataRefine
    if data then
        self.ui.m_nodeRefineTitle:setVisible(true)
        self.ui.m_nodeRefineResult:setVisible(true)
        local fileUtils = cc.FileUtils:getInstance()
        self.ui.m_nodeRefineAnim:removeAllChildren()
        if data.refineSuccess == "1" then   -- 成功
            self.ui.m_nodeRefineSuc:setVisible(true)
            self.ui.m_nodeRefineFail:setVisible(false)
    
            self.ui.m_labelRefineTitle:setString(getLang("52132224")) --52132224=精炼成功！
            self.ui.m_labelRefineDesc:setString(getLang("52132225"))  --52132225=精诚所至金石为开，恭喜您精炼成功！
    
            local plistPath = string.format("%sdresource/skinparticle/ani2_success_lizi1.plist", fileUtils:getWritablePath())
            local particle1 = ParticleController:call("createParticleForLua", plistPath)
            if particle1 then
                self.ui.m_nodeRefineAnim:addChild(particle1)
            end
            plistPath = string.format("%sdresource/skinparticle/ani2_success_lizi2.plist", fileUtils:getWritablePath())
            local particle2 = ParticleController:call("createParticleForLua", plistPath)
            if particle2 then
                self.ui.m_nodeRefineAnim:addChild(particle2)
            end
        else
            self.ui.m_nodeRefineSuc:setVisible(false)
            self.ui.m_nodeRefineFail:setVisible(true)
    
            self.ui.m_labelRefineTitle:setString(getLang("52132222")) --52132222=精炼失败
            self.ui.m_labelRefineDesc:setString(getLang("52132223"))  --52132223=本次精炼失败，您将获得以下物品
    
            if data.backResult then
                createTableFlyReward(data.backResult)
            end
            local plistPath = string.format("%sdresource/skinparticle/ani3_lose_lizi.plist", fileUtils:getWritablePath())
            local particle = ParticleController:call("createParticleForLua", plistPath)
            if particle then
                self.ui.m_nodeRefineAnim:addChild(particle)
            end
    
            for index = 1, 2 do
                local value = data.backResult[index].value
                if value then
                    local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",value.itemId,"icon")
                    local iconFrame = CCLoadSprite:call("getSF", string.format("%s.png", iconName))
                    if iconFrame then
                        self.ui["m_sprItem" .. index]:setSpriteFrame(iconFrame)
                        CCCommonUtilsForLua:call('setSpriteMaxSize', self.ui["m_sprItem" .. index], 50)
                    end
    
                    local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",value.itemId,"name")
                    self.ui["m_labelItemName" .. index]:setString(getLang(iconName))
                    self.ui["m_labelItemCnt" .. index]:setString(string.format("+%s", value.addNum))
                end
            end
        end
        self:refreshGoods()
    end
end

function EquipmentGemRefineNewView:resetRefine()
    if self.refineResult and EquipmentGemController.DataRefine then
        EquipmentGemController.DataRefine = nil
    end
end

function EquipmentGemRefineNewView:refreshAnimItems(data)
    if data and data.animItems then
        local list = string.split(data.animItems, ";")
        local seq = cc.Sequence:create(
            cc.EaseSineIn:create(cc.ScaleTo:create(0.2, 1.2)),
            cc.EaseSineIn:create(cc.ScaleTo:create(0.2, 1)),
            cc.EaseSineIn:create(cc.ScaleTo:create(0.2, 1.2)),
            cc.EaseSineIn:create(cc.ScaleTo:create(0.2, 1)),
            cc.EaseSineIn:create(cc.ScaleTo:create(0.2, 1.2)),
            cc.EaseSineIn:create(cc.ScaleTo:create(0.2, 1))
        )
        for i,v in ipairs(list or {}) do
            if Goods_1 == v then
                self.ui.m_nodeGoods1:stopAllActions()
                self.ui.m_nodeGoods1:runAction(seq)
            elseif Goods_2 == v then
                self.ui.m_nodeGoods2:stopAllActions()
                self.ui.m_nodeGoods2:runAction(seq)
            end
        end
    end
end

function EquipmentGemRefineNewView:update(data)
    if data then
        data = dictToLuaTable(data)
    end
    if self.tabIndex == 1 then
        self:resetFilter()
        
    elseif self.tabIndex == 2 then
        if table.isNilOrEmpty(data) == false then
            self.refineGemId = data.gemId
            self.refineRate = data.rate
            self.refineConsume = data.consume
        end
    end
    self.tempAdd1 = 0
    self.tempAdd2 = 0
    self:refreshTempAdd()
    
    self:refreshGoods()
    self:refresh(self.tabIndex)
    self:refreshAnimItems(data)
end

function EquipmentGemRefineNewView:opTempAdd(op, refine)
    local list = string.split(refine or "", ";")
    if #list >= 2 then
        if Goods_1 == list[1] then
            if op then
                self.tempAdd1 = self.tempAdd1 + atoi(list[2])
            else
                self.tempAdd1 = self.tempAdd1 - atoi(list[2])
            end
        elseif Goods_2 == list[1] then
            if op then
                self.tempAdd2 = self.tempAdd2 + atoi(list[2])
            else
                self.tempAdd2 = self.tempAdd2 - atoi(list[2])
            end
        end
        self.tempAdd1 = math.max(0, self.tempAdd1)
        self.tempAdd2 = math.max(0, self.tempAdd2)
        return true
    end
    return false
end

function EquipmentGemRefineNewView:refreshTempAdd()
    -- 6668=宝石分解后获得宝石精华的数量提升{0}%
    local effect6668 = CCCommonUtilsForLua:call("getEffectValueByNum", 6668)
    if self.tempAdd1 > 0 then
        local x = self.ui.m_labelGoods1:getPositionX()
        x = x + self.ui.m_labelGoods1:getContentSize().width + 20
        self.ui.m_labelTempAdd1:setPositionX(x)
        if effect6668 > 0 then
            self.ui.m_labelTempAdd1:setString(string.format("+%d\n+%d", self.tempAdd1, math.floor(self.tempAdd1 * effect6668 / 100)))
        else
            self.ui.m_labelTempAdd1:setString(string.format("+%d", self.tempAdd1))
        end
    else
        self.ui.m_labelTempAdd1:setString('')
    end

    if self.tempAdd2 > 0 then
        local x = self.ui.m_labelGoods2:getPositionX()
        x = x + self.ui.m_labelGoods2:getContentSize().width + 20
        self.ui.m_labelTempAdd2:setPositionX(x)
        if effect6668 > 0 then
            self.ui.m_labelTempAdd2:setString(string.format("+%d\n+%d", self.tempAdd2, math.floor(self.tempAdd2 * effect6668 / 100)))
        else
            self.ui.m_labelTempAdd2:setString(string.format("+%d", self.tempAdd2))
        end
    else
        self.ui.m_labelTempAdd2:setString('')
    end
end

function EquipmentGemRefineNewView:updateTempAdd(dict)
    if dict then
        local data = dictToLuaTable(dict)
        if self:opTempAdd(data.op, data.refine) then
            self:refreshTempAdd()
        end
    end
end

function EquipmentGemRefineNewView:resetFilter()
    self.lastFilterType = nil
    self.lastFilterColor = nil
    self.lastFilterSite = nil
end

-- 重置精炼消耗的宝石
function EquipmentGemRefineNewView:resetRefineCost()
    self.ui.m_nodeCost1:setVisible(true)
    self.ui.m_nodeCost2:setVisible(true)
    self.ui.m_nodeCost3:setVisible(true)

    if nil == self.xmlGemCostList then
        self.xmlGemCostList = {}
        local xmldata = CCCommonUtilsForLua:getGroupByKey("gem_refine_by_gem")
        for _,v in pairs(xmldata or {}) do
            local by_gemid = string.splitNSep(v.by_gemid, ";")
            local make_rate = string.splitNSep(v.make_rate, ";")
            self.xmlGemCostList[v.gemid] = {}
            for ii,vv in ipairs(by_gemid or {}) do
                self.xmlGemCostList[v.gemid][vv] = make_rate[ii]
            end
        end
    end

    self.gemCostList = {}
    for _,v in ipairs(EquipmentGemController.Gems or {}) do
        if atoi(v.pos) == 0 and self.xmlGemCostList[self.refineGemId] and self.xmlGemCostList[self.refineGemId][v.id] then
            v.extra = {
                isSelect = 0,
                make_rate = self.xmlGemCostList[self.refineGemId][v.id],
            }
            table.insert(self.gemCostList, v)
        end
    end
    self.gemCostEffect = 0
    for index = 1, 3 do
        self.ui['m_nodeCostIcon' .. index]:removeAllChildren()
    end
    if #self.gemCostList >= 1 then
        self.ui.m_sprRed1:setVisible(true)
        self.ui.m_sprRed2:setVisible(true)
        self.ui.m_sprRed3:setVisible(true)
    else
        self.ui.m_sprRed1:setVisible(false)
        self.ui.m_sprRed2:setVisible(false)
        self.ui.m_sprRed3:setVisible(false)
    end
end

-- 刷新精炼消耗的宝石
function EquipmentGemRefineNewView:refreshRefineCostGem(index, gemuuid)
    local node = self.ui['m_nodeCostIcon' .. index]
    node:removeAllChildren()

    local var = nil
    for i,v in ipairs(self.gemCostList or {}) do
        if v.extra.isSelect == index then
            if v.uuid == gemuuid then
                node:setScale(0.5)
                EquipmentGemController:addGemIcon(v, node, nil, nil, true)
                local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", atoi(v.color))
                local bg = CCLoadSprite:call("createSprite", bgPath)
                CCCommonUtilsForLua:call('setSpriteMaxSize', bg, 100, true)
                node:addChild(bg, -1)
                self.ui['m_sprRed' .. index]:setVisible(false)
            else
                v.extra.isSelect = 0
            end
        end
    end

    self.gemCostEffect = 0
    local freeCount = 0
    for i,v in ipairs(self.gemCostList or {}) do
        if v.extra.isSelect > 0 then
            self.gemCostEffect = self.gemCostEffect + atoi(v.extra.make_rate)
        else
            freeCount = freeCount + 1
        end
    end

    for i = 1, 3 do
        if i ~= index then
            if self.ui['m_nodeCostIcon' .. i]:getChildrenCount() == 0 then
                self.ui['m_sprRed' .. i]:setVisible(freeCount > 0)
            end
        end
    end
    self:refreshEffect()
end

------------------------------
function EquipmentGemRefineNewView:gridAtIndex(tab, idx)
    idx = idx + 1
    if idx > #self.gemData then
        return nil
    end

    local data = self.gemData[idx]

    local grid = tab:dequeueGrid()
    if grid ~= nil then
        grid:setData(data)
    else
        grid = Drequire("game.equipment.gem.EquipmentGemRefineCell"):create(data)
    end

    return grid
end

function EquipmentGemRefineNewView:numberOfCellsInTableView(tab)
    return math.ceil(#self.gemData/4)
end

function EquipmentGemRefineNewView:numberOfGridsInCell( tab )
    return 4
end

function EquipmentGemRefineNewView:cellSizeForTable(tab, idx)
    return 155, 185
end

------------------------------
function EquipmentGemRefineNewView:mallGridAtIndex(tab, idx)
    idx = idx + 1
    if idx > #EquipmentGemController.MallGoods then
        return nil
    end

    local data = EquipmentGemController.MallGoods[idx]
    local grid = tab:dequeueGrid()
    if grid ~= nil then
        grid:setData(data)
    else
        grid = Drequire("game.equipment.gem.EquipmentGemRefineMallCell"):create(data)
    end

    return grid
end

function EquipmentGemRefineNewView:mallNumberOfCellsInTableView(tab)
    if table.isNilOrEmpty(EquipmentGemController.MallGoods) == false then
        return math.ceil(#EquipmentGemController.MallGoods / 2)
    end
    return 0
end

function EquipmentGemRefineNewView:mallNumberOfGridsInCell( tab )
    return 2
end

function EquipmentGemRefineNewView:mallCellSizeForTable(tab, idx)
    return 322, 260
end

function EquipmentGemRefineNewView:buyGoodsInMall(dict)
    if dict then
        local data = dictToLuaTable(dict)
        EquipmentGemController:reqMallBuy(data.shopId, data.count)
    end
end
------------------------------
function EquipmentGemRefineNewView:onEnter()
    registerScriptObserver(self, self.update, "EquipmentGemRefineView:update")
    registerScriptObserver(self, self.updateTempAdd, "EquipmentGemRefineView:updateTempAdd")
    registerScriptObserver(self, self.buyGoodsInMall, "EquipmentGemRefineView:buyGoodsInMall")
    registerScriptObserver(self, self.updateRefine, "EquipmentGemRefineView:updateRefine")
    registerScriptObserver(self, self.resetFilter, "EquipmentGemRefineView:resetFilter")
    registerScriptObserver(self, self.refreshGoods,  MSG_TOOL_FUSE)
end

function EquipmentGemRefineNewView:onExit()
    unregisterScriptObserver(self, "EquipmentGemRefineView:update")
    unregisterScriptObserver(self, "EquipmentGemRefineView:updateTempAdd")
    unregisterScriptObserver(self, "EquipmentGemRefineView:buyGoodsInMall")
    unregisterScriptObserver(self, "EquipmentGemRefineView:updateRefine")
    unregisterScriptObserver(self, "EquipmentGemRefineView:resetFilter")
    unregisterScriptObserver(self, MSG_TOOL_FUSE)
end

function EquipmentGemRefineNewView:onTouchBegan(x, y)
    self.touchX = x
    self.touchY = y
    if self.ui.m_nodeFilter:isVisible() and isTouchInsideVis(self.ui.m_bgFilter, x, y) == false then
        return true
    end
    return false
end

function EquipmentGemRefineNewView:onTouchMoved(x, y)
end

function EquipmentGemRefineNewView:onTouchEnded(x, y)
    if isTouchInsideVis(self.ui.m_bgFilter, x, y) == false then
        self.ui.m_nodeFilter:setVisible(false)
    end
end

-------------------------------------------------------------- 
function EquipmentGemRefineNewView:onClickBtnBack()
    self:resetRefine()
    PopupViewController:call("goBackPopupView")
end

-- 点击合并
function EquipmentGemRefineNewView:onClickBtnMerge()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("ComposeView"), "name")
    dict:setObject(CCString:create(tostring(Goods_2)), "itemId")
    LuaController:call("openPopViewInLua", dict)
end

-- 点击信息
function EquipmentGemRefineNewView:onClickBtnInfo()
    local params = {}
    params.title = getLang("165832") -- 165832=详情
    params.info = getLang("52132233")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    if view then
        PopupViewController:addPopupView(view)
    end
end

-- 点击页签
function EquipmentGemRefineNewView:onClickTabBtn(btn)
    local index = btn:getTag()
    if index == 3 then
        if not isFunOpenByKey("gem_dust_mall") then
            LuaController:flyHint("", "", getLang("102192"))--102192=功能未开启，敬请期待
            return
        end
    end
    self:refresh(index)
    if index > 1 then
        self.ui.m_nodeFilter:setVisible(false)
    end
end

function EquipmentGemRefineNewView:onOpenTabBtn(index)
    if index == 3 then
        if not isFunOpenByKey("gem_dust_mall") then
            LuaController:flyHint("", "", getLang("102192"))--102192=功能未开启，敬请期待
            return
        end
    end
    self:refresh(index)
    if index > 1 then
        self.ui.m_nodeFilter:setVisible(false)
    end
end

-- 点击过滤
function EquipmentGemRefineNewView:onClickBtnFilter()
    self.ui.m_nodeFilter:setVisible(not self.ui.m_nodeFilter:isVisible())
    self:refresh(1)
end

-- 点击过滤界面：镶嵌位置
function EquipmentGemRefineNewView:onClickBtnGemSite(btn)
    local index = btn:getTag()
    local name = "m_gemSelectSite" .. index
    self.ui[name]:setVisible(not self.ui[name]:isVisible())
    self:checkFilter()
end

-- 点击过滤界面：品质
function EquipmentGemRefineNewView:onClickBtnGemColor(btn)
    local index = btn:getTag()
    local name = "m_gemSelectColor" .. index
    self.ui[name]:setVisible(not self.ui[name]:isVisible())
    self:checkFilter()
end

-- 点击过滤界面：类型
function EquipmentGemRefineNewView:onClickBtnGemType(btn)
    local index = btn:getTag()
    local name = "m_gemSelectType" .. index
    self.ui[name]:setVisible(not self.ui[name]:isVisible())
    self:checkFilter()
end

-- 点击过滤界面：全选
function EquipmentGemRefineNewView:onClickBtnAllGem()
    self.ui.m_gemSelectAll:setVisible(not self.ui.m_gemSelectAll:isVisible())
    local vis = self.ui.m_gemSelectAll:isVisible()
    for index = 1, COUNT_SITE do
        self.ui["m_gemSelectSite" .. index]:setVisible(vis)
    end
    for index = 1, COUNT_COLOR do
        self.ui["m_gemSelectColor" .. index]:setVisible(vis)
    end
    self.ui.m_gemSelectType1:setVisible(vis)
    self.ui.m_gemSelectType2:setVisible(vis)
end

-- 点击过滤界面：确定
function EquipmentGemRefineNewView:onClickBtnGemOk()
    self:onClickBtnFilter()
end

function EquipmentGemRefineNewView:checkFilter()
    for i = 1, COUNT_SITE do
        if self.ui["m_gemSelectSite" .. i]:isVisible() == false then
            self.ui.m_gemSelectAll:setVisible(false)
            return
        end
    end
    for i = 1, COUNT_COLOR do
        if self.ui["m_gemSelectColor" .. i]:isVisible() == false then
            self.ui.m_gemSelectAll:setVisible(false)
            return
        end
    end
    for i = 1, COUNT_TYPE do
        if self.ui["m_gemSelectType" .. i]:isVisible() == false then
            self.ui.m_gemSelectAll:setVisible(false)
            return
        end
    end
    self.ui.m_gemSelectAll:setVisible(true)
end

-- 点击全选 
function EquipmentGemRefineNewView:onClickBtnAll()
    if self.isAllHint then
        self.isAllHint = false
        local YesNoDialog3 = Drequire('game.CommonPopup.YesNoDialog3')
        local txt = getLang("10200324", EquipmentGemController:getRefineMaxSelect())
        local view = YesNoDialog3.create("", txt, function() self:confirmSelectAll() end, nil)      	
        PopupViewController:addPopupView(view)
        view:freshTxtFunc({color=cc.c3b(189, 189, 189), fontSize = 22})

        -- YesNoDialog:call("showYesNoFun", getLang("10200324", EquipmentGemController:getRefineMaxSelect()),  -- 10200324=最大选取:{}，是否全选
        --     cc.CallFunc:create(function() self:confirmSelectAll() end), getLang("confirm"), nil, getLang("cancel_btn_label"))
    else
        self:confirmSelectAll()
    end
end

function EquipmentGemRefineNewView:confirmSelectAll()
    self.isSelectAll = not self.isSelectAll
    self.tempAdd1 = 0
    self.tempAdd2 = 0
    if self.isSelectAll then
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAll, getLang("102145"))--102145=全选
        for i,v in ipairs(self.gemData or {}) do
            v.extra.isSelect = false
        end
    else
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAll, getLang("101298"))--101298=取消全选
        local index = 0
        for i,v in ipairs(self.gemData or {}) do
            if atoi(v.lock) == 0 and index < EquipmentGemController:getRefineMaxSelect() then
                v.extra.isSelect = true
                index = index + 1
                self:opTempAdd(true, v.refine)
            else
                v.extra.isSelect = false
            end
        end
    end
    self:refreshTempAdd()
    self.m_tableView:reloadData()
end

-- 点击分解
function EquipmentGemRefineNewView:onClickBtnDecompose()
    local highColor = false
    local highLevel = false

    self.decomposeUuids = ""
    for i,v in ipairs(self.gemData or {}) do
        if v.extra.isSelect then
            if highColor == false then
                if atoi(v.color) >= 4 then
                    highColor = true
                end
            end
            if highLevel == false then
                if atoi(v.level) >= 2 then
                    highLevel = true
                end
            end
            if string.isNilOrEmpty(self.decomposeUuids) then
                self.decomposeUuids = v.uuid
            else
                self.decomposeUuids = string.join(";", self.decomposeUuids, v.uuid)
            end
        end
    end
    if string.isNilOrEmpty(self.decomposeUuids) == false then
        local view = Drequire("game.equipment.gem.EquipmentGemDecomposingView"):create(self.decomposeUuids, self)
        PopupViewController:addPopupView(view)
    end
end

function EquipmentGemRefineNewView:decomposeConfirm()
    local fileUtils = cc.FileUtils:getInstance()
    local atlas = string.format("%sdresource/sk_GemRefine1_face.atlas", fileUtils:getWritablePath())
    local json = string.format("%sdresource/skinparticle/baoshijinglian_fensan.json", fileUtils:getWritablePath())
    if fileUtils:isFileExist(atlas) and fileUtils:isFileExist(json) then
        local spine = IFSkeletonAnimation:call("create", json, atlas)
        if spine then
            spine:setAnimation(0, "animation", false)
            self.ui.m_nodeAnim:removeAllChildren()
            self.ui.m_nodeAnim:addChild(spine)
        end
    end
    self.isSelectAll = true
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAll, getLang("102145"))--102145=全选

    EquipmentGemController:reqDecompose(self.decomposeUuids)
end
--------------------------------------
-- 点击选取精炼宝石
function EquipmentGemRefineNewView:onClickBtnRefineSel()
    local view = Drequire("game.equipment.gem.EquipmentGemRefineSelectDialog").create()
    PopupViewController:addPopupView(view)
end

-- 点击精炼
function EquipmentGemRefineNewView:onClickBtnRefine()
    local data = {}
    --成功
    -- data.refineSuccess = "1"   -- 成功
    -- data.getGem = {}
    -- data.getGem.name = "221689"
    -- data.getGem.icon = "gem3_6"
    -- data.getGem.id = "41562155"

    --失败
    -- data.refineSuccess = "0"
    -- data.backResult = {}
    -- data.backResult[1]= {}
    -- data.backResult[2]= {}
    -- data.backResult[1].value = {}
    -- data.backResult[1].type = "7"
    -- data.backResult[1].value.origin = "25000"
    -- data.backResult[1].value.rewardAdd = "25000"
    -- data.backResult[1].value.itemId = "36007480"

    -- data.backResult[2].value = {}
    -- data.backResult[2].type = "7"
    -- data.backResult[2].value.origin = "100"
    -- data.backResult[2].value.rewardAdd = "100"
    -- data.backResult[2].value.itemId = "36007478"
    -- local view = Drequire("game.equipment.gem.EquipmentGemRefineResultDialog"):create(data)
    -- PopupViewController:addPopupView(view)

    if string.isNilOrEmpty(self.refineGemId) == false then
        local tinfo = ToolController:call("getToolInfoForLua", atoi(Goods_1))
        local count = tinfo and tinfo:call("getCNT") or 0
        if count >= atoi(self.costGoodsCount) then
            self.ui.m_btnRefine:setEnabled(false)
            self.ui.m_btnRefine:runAction(cc.Sequence:create(
                cc.DelayTime:create(3),
                cc.CallFunc:create(function()
                    self.ui.m_btnRefine:setEnabled(true)
                end)
            ))
            self.refineResult = false
            local byGemIds = nil
            for i,v in ipairs(self.gemCostList or {}) do
                if v.extra.isSelect > 0 then
                    if nil == byGemIds then
                        byGemIds = v.uuid
                    else
                        byGemIds = string.join(";", byGemIds, v.uuid)
                    end
                end
            end
            EquipmentGemController:reqRefine(self.refineGemId, byGemIds)
        else
            local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(Goods_1)
            if view then
                PopupViewController:call("addPopupView", view)
            else
                LuaController:flyHint("", "", getLang("102198"))  --102198=道具不足
            end
        end
    end
end

function EquipmentGemRefineNewView:onClickBtnShare()
    self.ui.m_sprYes:setVisible(not self.ui.m_sprYes:isVisible())
end

function EquipmentGemRefineNewView:onClickBtnRefineResult()
    if self.ui.m_sprYes:isVisible() then
        local name = CCCommonUtilsForLua:call("getPropByIdGroup","gem",self.refineGemId,"name")
        -- 52132232=我刚刚在精炼工坊成功的精炼出了{0}
        local text = getLang("52132232", getLang(name))
        ChatController:call("sendCountryOldChatFromStandalone", 1, 0, text, "", "", "") -- 发送到联盟频道
    end
    
    self:resetRefine()
    self:update()
end

function EquipmentGemRefineNewView:onClickBtnAdd(btn)
    local index = btn:getTag()
    local data = {}
    for _,v in ipairs(self.gemCostList or {}) do
        if v.extra.isSelect == 0 then
            v.extra.index = index
            table.insert(data, v)
        end
    end
    local view = Drequire("game.equipment.gem.EquipmentGemRefineCostDialog").create(self, index, data)
    PopupViewController:addPopupView(view)
end
--------------------------------------
function EquipmentGemRefineNewView:onClickBtnAddGoods3()
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(Goods_3)
    if view then
        PopupViewController:call("addPopupView", view)    
    end
end

-- 刷新商店
function EquipmentGemRefineNewView:onClickBtnRefresh()
    EquipmentGemController:reqMallRefresh()
end

function EquipmentGemRefineNewView:setTitleSp(index)
    local _stoneFrame = CCLoadSprite:call("getSF", SP_TITLE[index])
    if _stoneFrame then
        self.ui.m_spTtle:setSpriteFrame(_stoneFrame)
    end
    self.ui.m_nodeNumber:setVisible(index == 2)
    self.ui.m_btnFilter:setVisible(index == 1)
end

function EquipmentGemRefineNewView:initSearch()
    local FilterModelCtrl = Drequire("game.filter.gem.EquipmentBagFilterModelCtrl")
    self.m_modelCtrl = FilterModelCtrl.new() 
    self.m_modelCtrl:setXmlMode("gem_select")
    EquipmentGemController:setGemRefineNewViewFilterModel(self.m_modelCtrl)

    local node = Drequire("game.filter.OwnerFilterNode"):create()
    self.m_searchNode = node
    self.ui.m_nodeFilter:addChild(node)
    self.ui.m_nodeFilter:setVisible(false)
    node:setOnClickConfirmCallback(function()
        self:onSearch()
    end)
    node:setOnClickBgCallback(function()
        self:onClickBg()
    end)
    node:refreshNode(self.m_modelCtrl:getModels(), self.m_modelCtrl)
end

function EquipmentGemRefineNewView:search()
    self.gemData = self.m_modelCtrl:filter(self.m_totalGameData)
    self:setGemDataSelect(false)
    self.m_tableView:reloadData()
    self:checkButton()
    self:setAllSelect(false)
end

function EquipmentGemRefineNewView:onClickBg()
    self.ui.m_nodeFilter:setVisible(false)
end

function EquipmentGemRefineNewView:onSearch()
    self:search()
    self:onClickBg()
end

function EquipmentGemRefineNewView:onClickSearch()
    self.ui.m_nodeFilter:setVisible(not self.ui.m_nodeFilter:isVisible())
end

function EquipmentGemRefineNewView:setAllSelect(select)
    self.isSelectAll = select
    if not select then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAll, getLang("102145"))
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAll, getLang("101298"))
    end
end

function EquipmentGemRefineNewView:checkButton()
    if #self.gemData > 0 then
        self.ui.m_labelEmpty:setVisible(false)
        self.ui.m_btnAll:setEnabled(true)
        self.ui.m_btnDecompose:setEnabled(true)
    else
        self.ui.m_labelEmpty:setVisible(true)
        self.ui.m_btnAll:setEnabled(false)
        self.ui.m_btnDecompose:setEnabled(false)
    end
end

function EquipmentGemRefineNewView:setGemDataSelect(isSort)
    for i, v in ipairs(self.gemData) do
        v.extra = { isSelect = false }
    end

    if not isSort then
        return
    end

    table.sort(self.gemData, function(a, b)
        local aLevel = atoi(a.level)
        local bLevel = atoi(b.level)
        if aLevel ~= bLevel then
            return aLevel < bLevel
        else
            local aColor = atoi(a.color)
            local bColor = atoi(b.color)
            if aColor ~= bColor then
                return aColor < bColor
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

return EquipmentGemRefineNewView
