--[[
    RoleChangeHeroView
    领主详情-军事能力-选择英雄界面
]]

local RoleMilitaryController = require("game.RoleInfo.RoleMilitaryController").getInstance()

local RoleChangeHeroView = class("RoleChangeHeroView", PopupBaseView)

local UIName = {
    Old = "Old",
    New = "New",
}

-- 颜色-品质顺序 颜色=下标-1  （顺序：5金色、1橙色、4紫色、3蓝色、2绿色、0白色）
local QualityMap = { 0, 4, 1, 2, 3, 5 }

local COLUMN_OF_HERO_TABLE = 5 -- 英雄列表-列数

local HERO_BG = {
    "BG_yingxiongpinzhibeiban_bai.png",
    "BG_yingxiongpinzhibeiban_cheng.png",
    "BG_yingxiongpinzhibeiban_lv.png",
    "BG_yingxiongpinzhibeiban_lan.png",
    "BG_yingxiongpinzhibeiban_zi.png",
    "BG_yingxiongpinzhibeiban_jin.png",
}
function RoleChangeHeroView:create(cur_heroId, cur_dataTable, parent_view)
    local view = RoleChangeHeroView.new()
    Drequire("game.RoleInfo.RoleChangeHeroView_ui"):create(view)
    if view:initView(cur_heroId, cur_dataTable, parent_view) then
        return view
    end
    return false
end

function RoleChangeHeroView:ctor()

end

function RoleChangeHeroView:initView(cur_heroId, cur_dataTable, parent_view)
    CCLoadSprite:call("doResourceByCommonIndex", 3, true)
    self.m_parent_view = parent_view
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("confirm"))
    self.ui.m_titleLabel:setString(getLang("169041")) -- 169041=选择英雄
    self.ui.m_propertyLabel:setString(getLang("5600226")) -- 5600226=属性变化
    self.ui.m_heroLabel:setString(getLang("10200066"))    -- 10200066=英雄列表

    -- 军事能力界面已经选好的英雄
    self.m_cur_heroId_origin = cur_heroId -- 记录初始值
    self.m_cur_heroId = cur_heroId
    self.m_cur_dataTable = cur_dataTable

    self:initHeroArr()      -- 初始化英雄池
    self:initTableView()    -- 添加英雄列表

    -- 需要对比的新旧英雄
    self:updateHero(UIName.Old, self.m_cur_heroId)
    self:updateHero(UIName.New, "")

    -- 初始化属性加成数据缓存 - 按heroid
    self.m_military_data = {}
    self:updataMilitaryData(self.m_cur_heroId, self.m_cur_dataTable)

    -- 初次获取数据
    self:getSelectHeroMilitaryInfo(self.m_cur_heroId, true)

    -- 初始化属性对比数据
    self.m_new_dataTable = self.m_cur_dataTable
    self:updateTableView()

    self.m_last_sel_grid = nil
    return true
end

-- 初始化英雄池
function RoleChangeHeroView:initHeroArr()
    self.m_hero_arr = {}
    local arr = self:getCanMarchHeroArr()
    -- 军事能力界面未选择的情况下，默认设为第一个
    if self.m_cur_heroId == "" and #arr > 0 then
        self.m_cur_heroId = arr[1].id
    end

    -- 需要过滤掉外面选好的英雄
    for _, value in ipairs(arr) do
        if self.m_cur_heroId ~= value.id then
            table.insert(self.m_hero_arr, value)
        end
    end
end

function RoleChangeHeroView:getCanMarchHeroArr()
    local HeroManager = require("game.hero.HeroManager")
    local heroTable = HeroManager.getHeroInfo()
    local ret = {}
    if heroTable == nil then
        return nil
    end

    local i = 1
    for k,v in pairs(heroTable) do
        if v ~= nil then
            if v.obtain and v.state == HeroState.Free then
                ret[i] = v
                i = i + 1
            end
        end
    end

    -- 排序，先品质后等级
    table.sort(ret, function (left, right)
        if left.type == right.type then
            return left.level > right.level
        else
            return QualityMap[left.type+1] > QualityMap[right.type+1]
        end
    end)

    -- local hero_id_arr = {}
    -- for index, value in ipairs(ret) do
    --     hero_id_arr[index] = value.id
    -- end

    return ret
end

-- 属性加成数据缓存
function RoleChangeHeroView:getMilitaryData(heroId)
    return heroId and self.m_military_data[heroId] or nil
end

function RoleChangeHeroView:updataMilitaryData(heroId, dataTable)
    if heroId and heroId ~= "" then
        self.m_military_data[heroId] = dataTable
    end
end

-- 添加英雄列表
function RoleChangeHeroView:initTableView()
	local delegate = {}
	delegate.gridAtIndex              = function(tab, idx)  return self:gridAtIndexEx(tab, idx)           end
    delegate.numberOfCellsInTableView = function(tab)       return self:numberOfCellsInTableViewEx(tab)   end
    delegate.numberOfGridsInCell      = function(tab)       return self:numberOfGridsInCellEx(tab)        end
    delegate.gridSizeForTable         = function(tab, idx)  return self:cellSizeForTableEx(tab, idx)      end

    local list_size  = self.ui.m_listNode:getContentSize()
	self.m_tableViewHero = require("game.utility.TableViewMultiCol").new(CCSize(list_size.width,list_size.height))
	self.m_tableViewHero:setDelegate(delegate)
	self.m_tableViewHero:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableViewHero:setVerticalFillOrder(kCCTableViewFillTopDown)
	self.m_tableViewHero:setSwallowsTouches(true)
	self.ui.m_listNode:addChild(self.m_tableViewHero)
	self.m_tableViewHero:setPosition(cc.p(0, 0))
    self.m_tableViewHero:setAnchorPoint(cc.p(0, 0))
    self.m_tableViewHero:reloadData()
end

function RoleChangeHeroView:gridAtIndexEx(tab, idx)
    idx = idx + 1
    if idx > #self.m_hero_arr then
        return nil
    end

    local heroInfo = self.m_hero_arr[idx]
	local grid = tab:dequeueGrid()
	if grid ~= nil then
		grid:setData(heroInfo, idx)
	else
	 	grid = Drequire("game.RoleInfo.RoleChangeHeroCell"):create(heroInfo, idx, self)
	end

	return grid
end

function RoleChangeHeroView:numberOfCellsInTableViewEx(tab)
    return math.ceil(#self.m_hero_arr/COLUMN_OF_HERO_TABLE)
end

function RoleChangeHeroView:numberOfGridsInCellEx( tab )
    return COLUMN_OF_HERO_TABLE
end

function RoleChangeHeroView:cellSizeForTableEx(tab, idx)
    return 110, 120
end

-- 更新需要对比的英雄
function RoleChangeHeroView:updateHero(key_word, heroId)  -- key_word 类型 UIName，只有两种 "Old" "New"
    if key_word == UIName.Old or key_word == UIName.New then
        if key_word == UIName.Old then
            self.m_cur_heroId = heroId
        else
            self.m_new_heroId = heroId
        end

        local heroInfo = HeroManager.getHeroInfoById(heroId)
        if (heroInfo and heroId ~= "") then
            local picName = heroInfo.pic

            --【Awen】英雄换装
            if (CCCommonUtilsForLua:isFunOpenByKey("hero_avatar_chuzheng")) then
                local dict = CCDictionary:create()
                dict:setObject(CCString:create(heroId), "heroId")
                require("game.hero.HeroSkinManager").getInstance():fireCommonEvent("isHeroEquipSkin", dict)

                local status = 0
                if (dict:objectForKey("isEquip")) then
                    status = dict:valueForKey("isEquip"):intValue()
                end
                if(status == 1 and dict:objectForKey("skinId")) then
                    picName = picName..dict:valueForKey("skinId"):getCString()
                end
            end

            picName = picName..".png"
            if (CCLoadSprite:call("getSF", picName) == nil) then
                picName = "hero_head_1.png"
            end

            self.ui["m_picNode"..key_word]:removeAllChildren()
            local face = CCLoadSprite:call("createSprite", picName)
            face:setScale(0.6)
            self.ui["m_picNode"..key_word]:addChild(face)
            self.ui["m_name"..key_word]:setString(getLang(heroInfo.name))
            self.ui["m_lvLabel"..key_word]:setString("Lv."..heroInfo.level)

            local curStar = heroInfo.star
            -- local totalcnt = tonumber(heroInfo.star_max_level)
            self.ui["m_nodeStarBuff"..key_word]:removeAllChildren()
            for i = 1, curStar do
                local iconStar = 'icon_xingxing01.png'

                local frame = CCLoadSprite:call('getSF', iconStar)
                if frame then
                    local spr = CCLoadSprite:createSprite(iconStar)
                    if spr then
                        spr:setPosition(cc.p((i-1) * 18, 0))
                        spr:setScale(0.35)
                        self.ui["m_nodeStarBuff"..key_word]:addChild(spr)
                    end
                end
            end

            --英雄背景
            local heroType = heroInfo.type
            local frame = CCLoadSprite:call("getSF", HERO_BG[atoi(heroType) + 1])
            if frame then
                self.ui["m_cellBg"..key_word]:setVisible(true)
                self.ui["m_cellBg"..key_word]:setSpriteFrame(frame)
            end
        else
            self:clearUI(key_word)
        end
    end
end

function RoleChangeHeroView:clearUI(key_word)
    if key_word == UIName.Old or key_word == UIName.New then
        self.ui["m_picNode"..key_word]:removeAllChildren()
        self.ui["m_name"..key_word]:setString("")
        self.ui["m_cellBg"..key_word]:setVisible(false)
        self.ui["m_lvLabel"..key_word]:setString("")
    end
end

-- 刷新右侧对比英雄数据
function RoleChangeHeroView:updateSelectHero(params_dict)
    local params = dictToLuaTable(params_dict)
    -- dump(params, "-------- updateSelectHero")
    local infoDic = params["infoDic"]
    if infoDic then
        local heroId = infoDic["generalId"]
        local is_left = infoDic["forHeroChange"] == 1
        if is_left then
            self:updateHero(UIName.Old, heroId)
            -- 策划的奇葩需求...左边未选择时，也要对比数据，所以数据设置在右边 m_new_dataTable
            self.m_new_dataTable = RoleMilitaryController.getInstance():generateSimpleData(params["data"])
        else
            -- 策划的奇葩需求
            if self.m_cur_heroId_origin == "" then
                self.m_cur_dataTable = self:getMilitaryData(self.m_cur_heroId)
                self.m_cur_heroId_origin = self.m_cur_heroId
            end

            self:updateHero(UIName.New, heroId)
            self.m_new_dataTable = RoleMilitaryController.getInstance():generateSimpleData(params["data"])
        end
        self:updataMilitaryData(heroId, self.m_new_dataTable)
        self:updateTableView()
    end
end

-- 刷新属性列表
function RoleChangeHeroView:updateTableView()
    local temp_data = {}
    for index, value in ipairs(self.m_new_dataTable or {}) do
        local temp_value = {
            effort_name = value.effort_name,
            sum_max = value.sum_max,
            old_sum_cur = self.m_cur_dataTable[index].sum_cur or 0,
            new_sum_cur = value.sum_cur,
        }

        -- dump(temp_value, "temp_value")
        table.insert(temp_data, temp_value)
    end

    self.ui:setTableViewDataSource("m_tableView", temp_data)
end

-- 英雄选择Cell
function RoleChangeHeroView:onClickHeroCell(cell, heroId)
    if self.m_last_sel_grid then
        if self.m_last_sel_grid.m_data.id == heroId then
            return
        end
        self.m_last_sel_grid:unselectHero()
    end
    self.m_last_sel_grid = cell

    local dataTable = self:getMilitaryData(heroId)
    if dataTable then
        self:updateHero(UIName.New, heroId)
        self.m_new_dataTable = dataTable
        self:updataMilitaryData(heroId, self.m_new_dataTable)
        self:updateTableView()
    else
        self:getSelectHeroMilitaryInfo(heroId, false)
    end
end

function RoleChangeHeroView:getSelectHeroMilitaryInfo(heroId, is_left)
    local dragonUuid = "";
    local dragonInfo = DragonController:call("getInstance"):call("getDragonInfoByIndex", self.m_parent_view.m_dragonIndex)
    if dragonInfo ~= nil then
        dragonUuid = dragonInfo:call("getUuid")
    end
    local params = {
        generalId    = heroId,
        petDragonUid = dragonUuid,
        aormationId  = self.m_parent_view.m_aormationId,
        forHeroChange = is_left and 1 or 2,
    }
    RoleMilitaryController.getInstance():getMilitaryInfo(params)
end

function RoleChangeHeroView:onEnter()
    registerScriptObserver(self, self.updateSelectHero       , "RoleChangeHeroView.updateTableView")
end

function RoleChangeHeroView:onExit()
    unregisterScriptObserver(self, "RoleChangeHeroView.updateTableView")
end

function RoleChangeHeroView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function RoleChangeHeroView:onOKButtonClick()
    local heroId = self.m_new_heroId ~= "" and self.m_new_heroId or self.m_cur_heroId
    CCSafeNotificationCenter:postNotification(MessageType.MSG_BATTLEHERO_SELECTED_HERO, CCString:create(heroId))
    PopupViewController:call("removePopupView", self)
end

return RoleChangeHeroView
