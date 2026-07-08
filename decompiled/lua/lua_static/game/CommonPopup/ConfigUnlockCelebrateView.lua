--[[
    ConfigUnlockCelebrateView — 通用「配置驱动」解锁庆贺弹框
    使用 BuildingUnlockFeatureView.ccbi 作为 UI 模板，纯展示：
    通过 UnlockPresenter.resolveTableToken 从 detailRow 中解析 pic/name。
    若解析不到则展示空背景（便于策划查问题）。

    entry 字段：
      detailRow  table   解锁控制明细行（含 unlock_popup_pic / unlock_popup_name / unlock_popup_title）
      lookupId   number  配置表主键 id，用于 resolveTableToken 查表
      pic        string  可选，直接提供图标文件名（优先级高于 detailRow）
      name       string  可选，直接提供显示名称（优先级高于 detailRow）
      title      string  可选，直接提供标题文案 id（优先级高于 detailRow.unlock_popup_title）

    标题 m_pLabelLevel：取 entryList 中 order 最大那条 detailRow 的 unlock_popup_title
    （与 UnlockFeatureCheck 全解锁 present 规则一致）；无配置则隐藏标题。

    用法:
      PopupViewController:call("addPopupView", ConfigUnlockCelebrateView:createBatch(entryList))
]]

local UnlockPresenter = require("unlock_system.UnlockPresenter")

local ConfigUnlockCelebrateView = class("ConfigUnlockCelebrateView", function()
    return PopupBaseView:call("create")
end)



local ICON_WIDHT = 80

--- 多 entry 时按 order 取最优先明细行（与 UnlockFeatureCheck max_order_present 一致），解析弹窗标题
local function resolvePopupTitle(entryList)
    local bestEnt = nil
    local maxOrder = -1
    for _, ent in ipairs(entryList or {}) do
        local row = ent.detailRow or {}
        local orderNum = tonumber(row.order) or 1
        if orderNum > maxOrder then
            maxOrder = orderNum
            bestEnt = ent
        end
    end
    if not bestEnt then
        return ""
    end
    local titleId = bestEnt.title
    if not titleId or titleId == "" then
        local row = bestEnt.detailRow or {}
        titleId = row.unlock_popup_title
    end
    if not titleId or titleId == "" then
        return ""
    end
    local langStr = getLang(titleId)
    return (langStr and langStr ~= "") and langStr or titleId
end

--- 弹窗内 cell：图标 + 名称（使用 BuildingUnlockFeatureCell.ccbi）
local ConfigUnlockCelebrateCell = class("ConfigUnlockCelebrateCell", cc.Layer)

function ConfigUnlockCelebrateCell:create(pngName, name)
    local view = ConfigUnlockCelebrateCell:new()
    utils.getExtendClass("Template_ui"):create(view, "BuildingUnlockFeatureCell.ccbi", 0, nil, true, nil)
    if view:initView(pngName, name) then
        return view
    end
    return nil
end

function ConfigUnlockCelebrateCell:initView(pngName, name)
    if pngName and pngName ~= "" then
        local icon = CCLoadSprite:call("createSprite", pngName)
        if icon and not tolua.isnull(icon) then
            local iconSize = icon:getContentSize()
            local iconHeight = iconSize.height
            if iconHeight > ICON_WIDHT then
                icon:setScale(ICON_WIDHT / iconHeight)
            end
            local nodeIcon = self.ui.m_pNodeIcon
            if nodeIcon then
                nodeIcon:addChild(icon)
                icon:setPosition(0, 0)
            end
        end
    end
    self.ui.m_pMarqueeName:setString(name or "")
    return true
end

--- 单条解锁庆贺（保持兼容旧接口）
function ConfigUnlockCelebrateView:create(detailRow, lookupId)
    return self:createBatch({
        { detailRow = detailRow, lookupId = lookupId },
    }, nil)
end

--- 同一弹板展示多条解锁；entryList: { { detailRow=, lookupId=, pic=, name= }, ... }
function ConfigUnlockCelebrateView:createBatch(entryList, onCloseCallback)
    CCLoadSprite:call("doResourceByCommonIndex", 502, true, false)
    CCLoadSprite:call("doResourceByCommonIndex", 201, true, false)

    if not entryList or #entryList == 0 then
        return nil
    end
    local ret = ConfigUnlockCelebrateView.new()
    ret._onCelebrateClose = onCloseCallback
    if ret:initViewBatch(entryList) == false then
        ret = nil
    end
    return ret
end

function ConfigUnlockCelebrateView:onCleanup()
    if self._onCelebrateClose then
        local cb = self._onCelebrateClose
        self._onCelebrateClose = nil
        pcall(cb)
    end
end

function ConfigUnlockCelebrateView:initView(detailRow, lookupId)
    return self:initViewBatch({
        { detailRow = detailRow, lookupId = lookupId },
    })
end

--- entryList: { { detailRow=, lookupId=, pic=, name= }, ... }
--- pic/name 优先取 entry 直接传入的值；否则通过 resolveTableToken 从 detailRow 解析
--- 解析不到则只展示空背景，便于策划查问题
function ConfigUnlockCelebrateView:initViewBatch(entryList)
    Drequire("game.CommonPopup.BuildingUnlockFeatureView_ui"):create(self, 5)
    self:call("setModelLayerOpacity", 0)

    local winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(winSize)

    -- CCB 根节点 touchEnabled 会抢走触摸且不关闭，交给 PopupBaseView 自身处理
    if self.ui and self.ui.nodeccb and self.ui.nodeccb.setTouchEnabled then
        self.ui.nodeccb:setTouchEnabled(false)
    end

    local titleStr = resolvePopupTitle(entryList)
    if self.ui.m_pLabelLevel then
        if titleStr ~= "" then
            self.ui.m_pLabelLevel:setString(titleStr)
            self.ui.m_pLabelLevel:setVisible(true)
        else
            self.ui.m_pLabelLevel:setVisible(false)
        end
    end

    -- 解析每条 entry 的 pic / name
    local icons = {}
    for _, ent in ipairs(entryList or {}) do
        local lookupId = tonumber(ent.lookupId or (ent.detailRow and ent.detailRow.id)) or 0
        local row = ent.detailRow or {}

        -- pic：优先 entry 直接提供，否则通过 resolveTableToken 从 detailRow 解析
        local picBase = ""
        if ent.pic and ent.pic ~= "" then
            picBase = ent.pic
        else
            picBase = UnlockPresenter.resolveTableToken(row.unlock_popup_pic or "", lookupId)
        end

        -- name：优先 entry 直接提供，否则通过 resolveTableToken 解析
        local nameStr = ""
        if ent.name and ent.name ~= "" then
            local langStr = getLang(ent.name)
            nameStr = (langStr and langStr ~= "") and langStr or ent.name
        else
            local nameToken = UnlockPresenter.resolveTableToken(row.unlock_popup_name or "", lookupId)
            if nameToken ~= "" then
                local langStr = getLang(nameToken)
                nameStr = (langStr and langStr ~= "") and langStr or nameToken
            end
        end

        -- 始终创建 cell（pic 为空时仅展示 name，空背景便于策划查问题）
        if picBase ~= "" and not string.match(picBase, "%.png$") then
            picBase = picBase .. ".png"
        end
        local cell = ConfigUnlockCelebrateCell:create(picBase ~= "" and picBase or nil, nameStr)
        if cell then
            icons[#icons + 1] = cell
        end
    end

    local iconNum = #icons
    -- 最多展示6个
    if iconNum > 6 then
        iconNum = 6
    end

    self.ui.m_bg02:setVisible(iconNum <= 3)
    self.ui.m_bg01:setVisible(iconNum > 3)

    if iconNum == 1 then
        self.ui.m_pNodeItem2:addChild(icons[1])
    elseif iconNum == 2 then
        self.ui.m_pNodeItem1:addChild(icons[1])
        self.ui.m_pNodeItem3:addChild(icons[2])
    elseif iconNum == 3 then
        self.ui.m_pNodeItem4:addChild(icons[1])
        self.ui.m_pNodeItem5:addChild(icons[2])
        self.ui.m_pNodeItem6:addChild(icons[3])
    elseif iconNum == 4 then
        self.ui.m_pNodeItem1:addChild(icons[1])
        self.ui.m_pNodeItem2:addChild(icons[2])
        self.ui.m_pNodeItem3:addChild(icons[3])
        self.ui.m_pNodeItem4:addChild(icons[4])
    elseif iconNum == 5 then
        self.ui.m_pNodeItem1:addChild(icons[1])
        self.ui.m_pNodeItem2:addChild(icons[2])
        self.ui.m_pNodeItem3:addChild(icons[3])
        self.ui.m_pNodeItem4:addChild(icons[4])
        self.ui.m_pNodeItem5:addChild(icons[5])
    elseif iconNum == 6 then
        self.ui.m_pNodeItem1:addChild(icons[1])
        self.ui.m_pNodeItem2:addChild(icons[2])
        self.ui.m_pNodeItem3:addChild(icons[3])
        self.ui.m_pNodeItem4:addChild(icons[4])
        self.ui.m_pNodeItem5:addChild(icons[5])
        self.ui.m_pNodeItem6:addChild(icons[6])
    end

    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        self:setScale(1.85)
    end

    return true
end

--- CCB 关闭按钮回调（UI 层自动转发）
function ConfigUnlockCelebrateView:onControlButton17()
    self:onCloseBtnClick()
end



function ConfigUnlockCelebrateView:onCloseBtnClick()

    runTimeDelayFunc(self, function()
        if tolua.isnull(self) then
            return
        end
        PopupViewController:call("removePopupView", self)
    end, 0)
end

return ConfigUnlockCelebrateView
