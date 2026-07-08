--七日登录奖励主界面
local SevenDaySignInCtl = require("game.activity.seven_day_sign_in.SevenDaySignInCtl")
local SignInRewardState = SevenDaySignInCtl.SignInRewardState
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

local SevenDaySignInRewardCell = class("SevenDaySignInRewardCell", cc.Layer)

function SevenDaySignInRewardCell:create(day, ownerView)
    local cell = SevenDaySignInRewardCell.new()
    cell.m_day = tonumber(day) or 1
    cell.m_ownerView = ownerView
    cell.m_useCell2 = cell.m_day == 7
    local ccbName = cell.m_useCell2 and "SevenDaySignInRewardCell2.ccbi" or "SevenDaySignInRewardCell1.ccbi"
    utils.getExtendClass("Template_ui"):create(cell, ccbName, 0, nil, true, { "onButtonReward" })
    -- 创建 touchLayer 用于物品长按描述
    local touchLayer = cc.Layer:create()
    touchLayer:setName("itemTouchLayer")
    local btn = cell.ui and cell.ui.m_pButtonReward
    if btn then
        local btnSize = btn:getContentSize()
        touchLayer:setContentSize(btnSize)
        local btnX, btnY = btn:getPosition()
        local ap = btn:getAnchorPoint()
        touchLayer:setPosition(btnX - btnSize.width * ap.x, btnY - btnSize.height * ap.y)
    end
    cell:addChild(touchLayer)
    cell.m_touchLayer = touchLayer
    return cell
end

function SevenDaySignInRewardCell:playClickSound()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function SevenDaySignInRewardCell:onButtonReward(pSender, event)
    if CCControlEventTouchUpInside and event ~= CCControlEventTouchUpInside then
        return
    end
    self:playClickSound()
    local ctl = SevenDaySignInCtl.getInstance()
    local row = ctl:getRewardByDay(self.m_day)
    if row and row.state == SignInRewardState.CAN_REWARD then
        ctl:reqReceiveReward(self.m_day)
        return
    end
    -- Day 7: not claimable -> show dragon spine preview
    if self.m_day == 7 and (not row or row.state ~= SignInRewardState.RECEIVED) then
        local SevenDayDragonSpineView = Drequire("game.activity.seven_day_sign_in.SevenDayDragonSpineView")
        local view = SevenDayDragonSpineView:create()
        PopupViewController:addPopupView(view)
    end
end

function SevenDaySignInRewardCell:refreshDayLabel()
    if not self.ui or not self.ui.m_pLabelDay then
        return
    end
    self.ui.m_pLabelDay:setString(getLang("53152922", self.m_day))
end

function SevenDaySignInRewardCell:refreshRewardIcon(row)
    if not self.ui or not self.ui.m_pNodeIcon then
        return
    end
    self.ui.m_pNodeIcon:removeAllChildren()
    local numLabel = self.ui.m_pLabelNum
    if numLabel then
        numLabel:setString("")
    end
    if not row or not row.itemId or row.itemId == "" then
        return
    end

    local num = math.floor(tonumber(row.itemNum) or 0)
    local itemData = {
        type = 0,
        itemId = row.itemId,
        num = num > 0 and num or nil,
    }
    -- 第 7 天用大格 CCB，图标略放大；其余天 64
    local iconSize = self.m_useCell2 and 136 or 80

    -- 基础资源 (itemId < 10) 不在 goods 表，描述需要手动构建
    if atoi(row.itemId) < 10 and num > 0 then
        local resourceName = CCCommonUtilsForLua:call("getResourceNameByType", atoi(row.itemId))
        itemData.newDesc = getLang("53152922", num) .. " " .. resourceName
    end

    local iconNode = self.ui.m_pNodeIcon
    -- 数量用 CCB 的 m_pLabelNum（须挂在 m_pNodeIcon 外，否则 removeAllChildren 会清掉）
    LibaoCommonFunc.createItemInfoShow(itemData, iconNode, iconSize, nil, numLabel, nil, true, self, nil, {touchLayer = self.m_touchLayer})
    -- 去掉品质色底框（createGoodsIcon / 资源类分支都会挂 GOODS_BG_TAG）
    local bg = iconNode:getChildByTag(GOODS_BG_TAG)
    if bg then
        bg:removeFromParent()
    end
end

function SevenDaySignInRewardCell:refreshReceivedOverlay(state)
    if not self.ui then
        return
    end
    local show = state == SignInRewardState.RECEIVED
    if self.ui.m_pScale9SpriteFinsih then
        self.ui.m_pScale9SpriteFinsih:setVisible(show)
    end
    if self.ui.m_pSpriteDJ then
        self.ui.m_pSpriteDJ:setVisible(show)
    end
end

function SevenDaySignInRewardCell:refreshRewardSpine(state)
    if not self.ui or not self.ui.m_pNodeSpine then
        return
    end

    local show = state == SignInRewardState.CAN_REWARD
    self.ui.m_pNodeSpine:setVisible(show)
    if not show then
        return
    end

    if self.m_rewardSpine then
        return
    end

    local spine = utils.createSpineAnimation("sk_SevenDayKuang.atlas", "SevenDayKuang.json")
    if not spine then
        return
    end

    if self.m_useCell2 then
        spine:setScaleX(172 / 148)
        spine:setScaleY(331 / 176 + 0.2)
    end
    spine:setAnimation(0, "animation", true)
    self.ui.m_pNodeSpine:addChild(spine)
    self.m_rewardSpine = spine
end

function SevenDaySignInRewardCell:refreshCell()
    if not self.ui then
        return
    end
    local ctl = SevenDaySignInCtl.getInstance()
    local row = ctl:getRewardByDay(self.m_day)
    local st = SignInRewardState.NOT_READY
    if row then
        st = tonumber(row.state) or SignInRewardState.NOT_READY
    end
    self:refreshDayLabel()
    self:refreshRewardIcon(row)
    if not self.m_useCell2 and self.ui.m_pSpriteBg then
        local png = self.m_day == 2 and "SevenDay_bg_001.png" or "SevenDay_bg_002.png"
        local frame = CCLoadSprite:call("loadResource", png)
        if frame then
            self.ui.m_pSpriteBg:setDisplayFrame(frame)
        end
    end
 --   self.ui.m_pSpriteBg:setVisible(false)
    self:refreshReceivedOverlay(st)
    self:refreshRewardSpine(st)
    if self.ui.m_pButtonReward then
        if self.m_useCell2 then
            self.ui.m_pButtonReward:setEnabled(st ~= SignInRewardState.RECEIVED)
        else
            self.ui.m_pButtonReward:setEnabled(st == SignInRewardState.CAN_REWARD)
        end
    end
end

local SevenDaySignInRewardView = class("SevenDaySignInRewardView", PopupBaseView)

function SevenDaySignInRewardView:create()
    local view = SevenDaySignInRewardView.new()
    Drequire("game.activity.seven_day_sign_in.SevenDaySignInRewardView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
    return nil
end

function SevenDaySignInRewardView:ctor()
    self.m_ctl = SevenDaySignInCtl.getInstance()
    self.m_cells = {}
    self.m_cellsInited = false
    self.m_timeScheduleId = nil
    self.m_nextClaimTimeMs = nil
end

function SevenDaySignInRewardView:initView()
    self:setHDPanelFlag(true)
    if self.ui then
        if self.ui.m_pLabelTittle then
            self.ui.m_pLabelTittle:setString(getLang("53152924"))
        end
        if self.ui.m_pLabelTittle1 then
            self.ui.m_pLabelTittle1:setString(getLang("53152925"))
        end
        if self.ui.m_pLabelTittle2 then
            local num = self.m_ctl:getRewardGoldNums()
            self.ui.m_pLabelTittle2:setString(getLang("53152928", num))
        end
        if self.ui.m_pLabelTimeTittle then
            self.ui.m_pLabelTimeTittle:setString(getLang("53152926"))
        end
        self:initBgSpine()
    end
    return true
end

function SevenDaySignInRewardView:initBgSpine()
    if not self.ui or not self.ui.m_pNodeSpine then
        return
    end

    self.ui.m_pNodeSpine:removeAllChildren()
    local spine = utils.createSpineAnimation("sk_SevenDayLong.atlas", "SevenDayLong.json")
    if not spine then
        return
    end

    spine:setAnimation(0, "animation", true)
    self.ui.m_pNodeSpine:addChild(spine)
    self.m_bgSpine = spine
end

function SevenDaySignInRewardView:initSevenDayCells()
    self.m_cells = {}
    for day = 1, 7 do
        local parent = self.ui["m_pNode" .. day]
        if parent then
            parent:removeAllChildren()
            local cell = SevenDaySignInRewardCell:create(day, self)
            parent:addChild(cell)
            self.m_cells[day] = cell
        end
    end
end

function SevenDaySignInRewardView:refreshFromProtocol()
    for d = 1, 7 do
        local c = self.m_cells[d]
        if c and c.refreshCell then
            c:refreshCell()
        end
    end
    self:refreshTimeAreaFromData()
end

function SevenDaySignInRewardView:onButtonShow()

    local SevenDayDragonSpineView = Drequire("game.activity.seven_day_sign_in.SevenDayDragonSpineView")
    local view = SevenDayDragonSpineView:create()
     PopupViewController:addPopupView(view)
end 
function SevenDaySignInRewardView:refreshTimeAreaFromData()
    if not self.ui or not self.ui.m_pLabelTime then
        return
    end
    local btn = self.ui.m_pButtonRewrd
    if self.m_ctl:areAllSignInRewardsClaimed() then
        self.m_nextClaimTimeMs = nil
        if btn then
            btn:setVisible(false)
        end
        self.ui.m_pLabelTime:setVisible(true)
        self.ui.m_pLabelTime:setString("奖励已领完")
        if self.ui.m_pLabelTimeTittle then
            self.ui.m_pLabelTimeTittle:setVisible(false)
        end
        return
    end
    if self.m_ctl:hasAnyClaimableReward() then
        self.m_nextClaimTimeMs = nil
        if btn then
            btn:setVisible(true)
            btn:setEnabled(true)
        end
        self.ui.m_pLabelTime:setVisible(false)
        if self.ui.m_pLabelTimeTittle then
            self.ui.m_pLabelTimeTittle:setVisible(false)
        end
        return
    end
    if btn then
        btn:setVisible(false)
    end
    local nextMs = self.m_ctl:getNearestFutureCanRewardTimeMs()
    self.m_nextClaimTimeMs = nextMs
    if not nextMs then
        self.ui.m_pLabelTime:setVisible(false)
        if self.ui.m_pLabelTimeTittle then
            self.ui.m_pLabelTimeTittle:setVisible(false)
        end
        return
    end
    self.ui.m_pLabelTime:setVisible(true)
    if self.ui.m_pLabelTimeTittle then
        self.ui.m_pLabelTimeTittle:setVisible(true)
    end
    self:updateTimeLabelImmediate()
end

function SevenDaySignInRewardView:updateTimeLabelImmediate()
    if not self.ui or not self.ui.m_pLabelTime then
        return
    end
    if self.m_ctl:areAllSignInRewardsClaimed() then
        return
    end
    if not self.m_nextClaimTimeMs then
        return
    end
    local nowMs = getTimeStamp() * 1000
    local leftMs = self.m_nextClaimTimeMs - nowMs
    if leftMs <= 0 then
        self.ui.m_pLabelTime:setVisible(false)
        if self.ui.m_pLabelTimeTittle then
            self.ui.m_pLabelTimeTittle:setVisible(false)
        end
        self.m_nextClaimTimeMs = nil
        self.m_ctl:reqUIData()
        return
    end
    local leftSec = math.floor(leftMs / 1000)
    self.ui.m_pLabelTime:setString(CC_SECTOA(leftSec))
end

function SevenDaySignInRewardView:onTimeTick(dt)
    self:updateTimeLabelImmediate()
end

function SevenDaySignInRewardView:playClickSound()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function SevenDaySignInRewardView:onControlButton10(pSender, event)
    if CCControlEventTouchUpInside and event ~= CCControlEventTouchUpInside then
        return
    end
    self:playClickSound()
    if not self.m_ctl:check() then
        return
    end
    local baseId = self.m_ctl:getRewardPreviewDragonId()
    local SevenDayDragonBuffView = Drequire("game.activity.seven_day_sign_in.SevenDayDragonBuffView")
    local viewSize = self:getContentSize()
    local view = SevenDayDragonBuffView:create(baseId, viewSize)
    if not view then
        view = SevenDayDragonBuffView:create("109001", viewSize)
    end
    PopupViewController:addPopupView(view)
end

function SevenDaySignInRewardView:onButtonClose(pSender, event)
    if CCControlEventTouchUpInside and event ~= CCControlEventTouchUpInside then
        return
    end
    self:playClickSound()
    self:call("closeSelf")
end

function SevenDaySignInRewardView:onButtonRewrd(pSender, event)
    if CCControlEventTouchUpInside and event ~= CCControlEventTouchUpInside then
        return
    end
    self:playClickSound()
    if not self.m_ctl:hasAnyClaimableReward() then
        return
    end
    self.m_ctl:reqReceiveReward(-1)
end

function SevenDaySignInRewardView:onEnter()
    if not self.m_cellsInited then
        self:initSevenDayCells()
        self.m_cellsInited = true
    end
    self:refreshFromProtocol()
    gNotifierCenter:listen("msg_SevenDaySignIn_refresh", self.refreshFromProtocol, self)
    self.m_ctl:reqUIData()
    if not self.m_timeScheduleId then
        self.m_timeScheduleId = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:onTimeTick(dt)
        end, 1, false))
    end
    self:onTimeTick(0)
end

function SevenDaySignInRewardView:onExit()
    gNotifierCenter:ignore("msg_SevenDaySignIn_refresh", self.refreshFromProtocol, self)
    if self.m_timeScheduleId then
        self:getScheduler():unscheduleScriptEntry(self.m_timeScheduleId)
        self.m_timeScheduleId = nil
    end
end

return SevenDaySignInRewardView
