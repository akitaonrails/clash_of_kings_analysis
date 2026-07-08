--[[
    ChapterTasks 主界面
    负责章节标题、任务列表、底部奖励区和章节总奖励按钮的切换展示。
]]
local ChapterTasksView = class("ChapterTasksView", function()
    return PopupBaseView:create()
end)

ChapterTasksView.__index = ChapterTasksView
local ChapterTasksMgr = require("game.ChapterTasks.ChapterTasksMgr")

-- 创建章节任务弹窗，并把 chapterId 传给管理器。
function ChapterTasksView:create(chapterId)
    local view = ChapterTasksView.new()
    view.m_chapterId = chapterId
    Drequire("game.ChapterTasks.ChapterTasksView_ui"):create(view, 1)
    if view:initView() then
        return view
    end
end

-- 初始化界面资源和基础按钮文案。
function ChapterTasksView:initView()
    self.m_mgr = ChapterTasksMgr.getInstance()
    self.m_mgr:setCurrentChapterId(self.m_chapterId)
    CCLoadSprite:call("loadDynamicResourceByName", "ChapterTasks_face")

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("168522"))
    self:refreshView()
    return true
end

-- 刷新整个界面：标题、任务、底部奖励区、章节奖励按钮显示状态。
function ChapterTasksView:refreshView()
    local taskList = self.m_mgr:getTaskList() or {}
    local rewardList = self.m_mgr:getRewardList()
    local showChapterRewardBtn = self.m_mgr:isAllTaskRewarded()
    self:refreshBanner()

    local title, subTitle = self.m_mgr:getTitleAndSubtitle()
    self.ui.m_lblTitle:setString(title)
    self.ui.m_lblSubTitle:setString(subTitle)
    self.ui:setTableViewDataSource("m_tableView", taskList)
    self:refreshRewardTableView(rewardList)

    if self.ui.m_nodeRewardList then
        self.ui.m_nodeRewardList:setVisible(not showChapterRewardBtn)
    end
    if self.ui.m_btnGetReward then
        self.ui.m_btnGetReward:setVisible(showChapterRewardBtn)
    end

    local btnTitle = self.m_mgr:isRewardReceived() and getLang("168524") or getLang("168522")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, btnTitle)
    self.ui.m_btnGetReward:setEnabled(self.m_mgr:canReceiveReward())
end

-- 顶部 banner 图来自章节配置的 image 字段。
function ChapterTasksView:refreshBanner()
    if nil == self.ui or nil == self.ui.m_sprBanner then
        return
    end

    local picName = self.m_mgr:getBannerPicName()
    local spriteFrame = nil
    if not string.isNilOrEmpty(picName) then
        spriteFrame = CCLoadSprite:call("getSF", picName)
    end
    if not spriteFrame then
        spriteFrame = CCLoadSprite:call("getSF", "new_chapter_tasks_banner_1.png")
    end
    if spriteFrame then
        self.ui.m_sprBanner:setVisible(true)
        self.ui.m_sprBanner:setSpriteFrame(spriteFrame)
    else
        self.ui.m_sprBanner:setVisible(false)
    end
end

-- 奖励列表刷新前先调整可视区域，保证少奖励时左右居中。
function ChapterTasksView:refreshRewardTableView(rewardList)
    self:updateRewardTableViewLayout(rewardList)
    self.ui:setTableViewDataSource("m_tableViewRewards", rewardList)
end

-- 根据奖励数量动态调整奖励 tableView 的宽度和位置。
function ChapterTasksView:updateRewardTableViewLayout(rewardList)
    if nil == self.ui or nil == self.ui.m_tableViewRewards or nil == self.ui.m_nodeRewardList then
        return
    end

    local rewardCount = rewardList and #rewardList or 0
    local containerSize = self.ui.m_nodeRewardList:getContentSize()
    local tvp = self.ui.tvDict and self.ui.tvDict["m_tableViewRewards"] or nil
    local maxShowCount = 5
    local itemWidth = 100

    if maxShowCount > 0 then
        itemWidth = containerSize.width / maxShowCount
    end
    if tvp and tvp.cellSize and tvp.cellSize.width and tvp.cellSize.width > 0 then
        itemWidth = tvp.cellSize.width
    end

    local showCount = rewardCount
    if showCount <= 0 or showCount >= maxShowCount then
        showCount = maxShowCount
    end

    local viewWidth = math.min(containerSize.width, itemWidth * showCount)
    if showCount >= 5 then
        viewWidth = containerSize.width
    end
    local viewHeight = containerSize.height
    local offsetX = (containerSize.width - viewWidth) * 0.5

    self.ui.m_tableViewRewards:setViewSize(cc.size(viewWidth, viewHeight))
    self.ui.m_tableViewRewards:setPositionX(offsetX)
    self.ui.m_tableViewRewards:setPositionY(0)
    self.ui.m_tableViewRewards:setTouchEnabled(rewardCount > maxShowCount)
end

function ChapterTasksView:onBtnCloseClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:call("removePopupView", self)
end

-- 所有子任务领奖完成后，这个按钮才作为章节总奖励入口使用。
function ChapterTasksView:onBtnGetRewardClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.m_mgr:requestChapterReward()
end

-- 监听奖励详情、单任务领奖、章节领奖三个通知，并分别刷新或关闭界面。
function ChapterTasksView:onEnter()
    local function onRewardDetailBack(ref)
        if nil == ref then
            return
        end
        local rewardId = ref:getCString()
        if rewardId == self.m_mgr:getRewardId() then
            self:refreshView()
        end
    end

    local handler = self:registerHandler(onRewardDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")

    local function onTaskRewardBack(ref)
        self:refreshView()
    end

    local rewardHandler = self:registerHandler(onTaskRewardBack)
    CCSafeNotificationCenter:registerScriptObserver(self, rewardHandler, self.m_mgr:getTaskRewardNotifyKey())
    CCSafeNotificationCenter:registerScriptObserver(self, rewardHandler, self.m_mgr:getUIUpdateNotifyKey())

    local function onChapterRewardBack(ref)
        -- local chapterId = ""
        -- if ref and ref.getCString then
        --     chapterId = ref:getCString()
        -- end

        -- -- 最后一章领完后 mgr 的 currentChapterId 会被清空，需与打开界面时的 chapterId 比较
        -- if string.isNilOrEmpty(chapterId) or chapterId == tostring(self.m_chapterId or "") then
        --     PopupViewController:call("removePopupView", self)
        -- end
        PopupViewController:call("removePopupView", self)
    end

    local chapterRewardHandler = self:registerHandler(onChapterRewardBack)
    CCSafeNotificationCenter:registerScriptObserver(self, chapterRewardHandler, self.m_mgr:getChapterRewardNotifyKey())
end

-- 退出时清理所有通知监听，避免重复刷新和野指针回调。
function ChapterTasksView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    CCSafeNotificationCenter:unregisterScriptObserver(self, self.m_mgr:getTaskRewardNotifyKey())
    CCSafeNotificationCenter:unregisterScriptObserver(self, self.m_mgr:getUIUpdateNotifyKey())
    CCSafeNotificationCenter:unregisterScriptObserver(self, self.m_mgr:getChapterRewardNotifyKey())
end

return ChapterTasksView
