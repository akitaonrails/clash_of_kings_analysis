local ActivityMapleStoryConfig = require("game.activity.MapleStory.ActivityMapleStoryConfig").getInstance()
local ActivityMapleStoryMainView = class("ActivityMapleStoryMainView",
	function()
		return PopupBaseView:create()
	end
)

ActivityMapleStoryMainView.__index = ActivityMapleStoryMainView

function ActivityMapleStoryMainView:create()
	local view = ActivityMapleStoryMainView.new()
	Drequire("game.activity.MapleStory.ActivityMapleStoryMainView_ui"):create(view, 1)
	self.actCtl = require("game.activity.MapleStory.ActivityMapleStoryCtl").getInstance()

	if view:initView() then
		return view
	else
		return nil
	end
end

function ActivityMapleStoryMainView:ctor()
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_face")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_banner_face")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_bg_face")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_card_dao_1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_card_dao_1_icon_face")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_box_light_1_1")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_box_light_1_2")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_box_light_1_3")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_box_light_2_2")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_move")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_popup_face")
	CCLoadSprite:call("loadDynamicResourceByName", "Common_3")
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_01")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_03")
	CCLoadSprite:call("loadDynamicResourceByName", "Common_666")
end

function ActivityMapleStoryMainView:onEnter()
	registerScriptObserver(self, self.updateView, "MsgActivityMapleStoryGetData")
	
	self.actCtl:sendCmdGetData()
end

function ActivityMapleStoryMainView:onExit()
	unregisterScriptObserver(self, "MsgActivityMapleStoryGetData")
end

function ActivityMapleStoryMainView:initView()
	
	self.ui.m_lblTitle:setString(getLang("52792713"))
	self.ui.m_lblListTitle:setString(getLang("52792715"));

	if DynamicResourceController2:call("checkDynamicResource", "ActivityMapleStory_face") == false then --检查资源下载是否完成
		--E100091=领主大人，资源下载中，请稍后尝试操作。
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
		return false
	end

	LogController:postEventLog("BI_MAPLE_STORY_OPEN",{uid = PlayerInfoController:getUid(), time=getTimeStamp()})

	return true
end

function ActivityMapleStoryMainView:updateView()
	if next(self.actCtl:getInstance().m_data) then
		self.arrMap = self.actCtl:getInstance().m_data.array or {}
		local len = #self.arrMap
		if not table.isNilOrEmpty(self.arrMap) then
			for k,v in pairs(self.arrMap) do
				v["parent"] = self.ui.m_nodeList
				v["idx"] = len - k + 1 -- 为了兼容写死排序的问题，没办法非常坑
			end
		end
		self.ui:setTableViewDataSource("m_tableView1", self.arrMap)

		local tblEff = DataController.LuaEffectController:getMergeEffect(self.actCtl.m_data.effectAll)
		self.arrEffect = ActivityMapleStoryConfig:tblToArray(tblEff)
		self.ui:setTableViewDataSource("m_tableView2", self.arrEffect)
	end
end

--点击帮助
function ActivityMapleStoryMainView:onBtnHelpClick()
	local params = {}
	params.title = getLang("140072")
    params.info = getLang("52792733")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

return ActivityMapleStoryMainView