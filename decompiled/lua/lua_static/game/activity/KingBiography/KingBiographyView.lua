local KingBiographyUnlock = require("game.activity.KingBiography.KingBiographyUnlock")
local UnlockPresenter = require("unlock_system.UnlockPresenter")

-- 进入列王传主界面时触发脚本引导 54073579，由 functionopen 开关控制
local KINGDOM_BIOGRAPHY_ENTER_GUIDE_FUN_KEY = "kingdom_biography_enter_guide"
local KINGDOM_BIOGRAPHY_ENTER_GUIDE_SCRIPT = "54073579"

local KingBiographyView =
	class(
	"KingBiographyView",
	function()
		return PopupBaseView:call("create")
	end
)
KingBiographyView.__index = KingBiographyView

function KingBiographyView:create()
	local view = KingBiographyView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "kings_biography_face")
	CCLoadSprite:call("loadDynamicResourceByName", "kings_biography_face1")
	CCLoadSprite:call("loadDynamicResourceByName", "kings_biography_face2")
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
	CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon")
	Drequire("game.activity.KingBiography.KingBiographyView_ui"):create(view, 1)
	if view:initView() == false then
		return nil
	end
	return view
end

function KingBiographyView:initView()
	-- registerNodeEventHandler(self)
	if FunOpenController:isUnlock("fun_cokLegend", true) == false then
		return false
	end

	self.ctl = require("game.activity.KingBiography.KingBiographyController"):getInstance()
	self.ctl:doReqData()

	self.man = XEvtTimer:bindNode(self)
	self.man:on(
		"KingBiography:refreshData",
		function()
			self:refreshView(true)
		end
	)

	-- 首次仅刷新 UI；庆贺弹窗等 refreshData 后再检测，避免与网络回包各弹一次
	self:refreshView(false)

	self.faqWords = getLang("73106")
	if not self.faqWords or self.faqWords == "" or self.faqWords == getLang("default") then
		self.ui.m_btnFaq:setVisible(false)
	end

	return true
end

function KingBiographyView:onCleanup()
	self.man:off("KingBiography:refreshData")
end

function KingBiographyView:onEnter()
	self.ui.m_bookShelfTableView:setTouchEnabled(true)
	self:setTitleName(getLang("10010031"))
	if CCCommonUtilsForLua:isFunOpenByKey(KINGDOM_BIOGRAPHY_ENTER_GUIDE_FUN_KEY) then
		LuaScriptGuideController:getInstance():push(KINGDOM_BIOGRAPHY_ENTER_GUIDE_SCRIPT)
	end
end

function KingBiographyView:onExit()
	LuaScriptGuideController:getInstance():rmUI("kingdom_biography_first_book")
	self.ui.m_bookShelfTableView:setTouchEnabled(false)
end

function KingBiographyView:refreshView(tryUnlockCelebrate)
	tryUnlockCelebrate = tryUnlockCelebrate == true
	local list = {}
	local bookList = self.ctl:getBookList()

    -- 为了兼容以前的数据，此处不做大规模改动
    local isPageOpen = CCCommonUtilsForLua:isFunOpenByKey("kingdom_biography_page")
    if isPageOpen then
        local groupArr = {}
        local tempList = {}
        for _, bookType in ipairs(bookList) do
            local group = self.ctl:getBookGroup(bookType)
            if group == nil or not groupArr[group] then
                table.insert(tempList, bookType)
                if group then
                    groupArr[group] = true
                end
            end
        end
        bookList = tempList
    end

	local filtered = {}
	for _, bookType in ipairs(bookList or {}) do
		local configId = self.ctl:getBookConfigId(bookType)
		if KingBiographyUnlock.shouldShowBook(bookType, configId) then
			table.insert(filtered, bookType)
		end
	end
	bookList = filtered

	local line = {
		type = 2,
		books = {}
	}
	for k, v in ipairs(bookList or {}) do
		table.insert(line.books, v)
		if #line.books >= 3 then
			table.insert(list, line)
			line = {
				type = 2,
				books = {}
			}
		end
	end
	if #line.books > 0 then
		table.insert(list, line)
	end
	for i = #list + 1, 5 do
		table.insert(list, {
			type = 2,
			books = {}
		})
	end
	self.cellList = list
	LuaScriptGuideController:getInstance():rmUI("kingdom_biography_first_book")
	self.ui:setTableViewDataSource("m_bookShelfTableView", list)

	if tryUnlockCelebrate then
		-- 解锁检测完成后通过 onEntriesReady 统一弹出（便于后续多散落模块合并）
		KingBiographyUnlock.tryFireFirstUnlockForBookTypes(bookList, {
			getConfigId = function(bt) return self.ctl:getBookConfigId(bt) end,
			getBookConfig = function(bt) return self.ctl.configList[tonumber(bt)] end,
			onEntriesReady = function(entries, onClose)
				local dataPoolMgr = LuaScriptGuideController:getInstance().sys.dataPoolMgr
				local step = dataPoolMgr:getData("dy_Guide_X_17_kingdom_biography") or 0
				if step == 1 and #entries > 0 then
					UnlockPresenter.openCelebratePopupBatch(entries, onClose)
				end
			end,
		})
	end
end

function KingBiographyView:cellSizeForTable(tv, idx)
	if not self.cellList then
		return 0, 0
	end

	local data = self.cellList[idx + 1]
	if not data then
		return 0, 0
	end
	if data.type == 1 then
		return 640, 170
	else
		return 640, 233
	end
end

function KingBiographyView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = self.faqWords or getLang("73106")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return KingBiographyView
