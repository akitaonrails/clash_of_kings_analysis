--[[ 
	英雄招募：视图类
	2021.5.11	Awen
 ]]
local HeroRecruitView = class("HeroRecruitView", function() return PopupBaseView:create() end)
local HeroRecruitController = require("game.hero.recruit.HeroRecruitController").getInstance()

local LuaAdController = require("game.controller.LuaAdController").getInstance()

function HeroRecruitView.create()
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", "hero_recruitrank_face")
	CCLoadSprite:call("loadDynamicResourceByName", "HeroRecruit_face")
	CCLoadSprite:call("loadDynamicResourceByName", "HeroRecruit2_face")
	CCLoadSprite:call("loadDynamicResourceByName", "HeroRecruit3_face")
	cc.SpriteFrameCache:getInstance():addSpriteFrames('Dungeon_face/HeroRecruit_face.plist')
	local view = HeroRecruitView.new()
	Drequire("game.hero.recruit.HeroRecruitView_ui"):create(view, 0)

	view:initView()
	return view
end

function HeroRecruitView:initView()
	self.ui.m_nodeHeroList:setVisible(true)--isFunOpenByKey("hero_buff"))
	self.ui.m_nodeHeroPointsRank:setVisible(isFunOpenByKey("general_rank"))

	--英雄试炼
	require("game.HeroBP.HeroBPController").getInstance():createIcon(self.ui.m_nodeHeroBP)
	-- 
	require("game.hero.recruit.HeroRecruitController").getInstance():reqInfo()
end

function HeroRecruitView:refreshView()
	local data = HeroRecruitController.DrawList
	if table.isNilOrEmpty(data) then
		return
	end
	--城堡等级限制
	local function checkCityLvOpen(cityLvLimit)
		if not cityLvLimit or cityLvLimit == "" then
            return true
        end
        local cityLv = FunBuildController:call("getMainCityLv") + FunBuildController:call("getMainCityHonorLv")
        cityLvLimit = tonumber(cityLvLimit)
        return cityLv >= cityLvLimit
    end

	self.data = {}
	local now = getTimeStamp()
	local xmlData = CCCommonUtilsForLua:getGroupByKey("general_draw_new_main")
	for i,v in ipairs(data or {}) do
		v.start = atoi(v.start)
		v["end"] = atoi(v["end"])
		local temp = xmlData[v.drawId]
		if v.start == -1 and v["end"] == -1 then
			v.data = temp
			if checkCityLvOpen(temp.cityLvLimit) then
				table.insert(self.data, v)
			end
		
		else
			v.start = v.start / 1000
			v["end"] = v["end"] / 1000
			if v.start <= now and now < v["end"] then
				v.data = xmlData[v.drawId]
				if checkCityLvOpen(temp.cityLvLimit) then
				   table.insert(self.data, v)
				end
			end
		end
	end
    self.ui:setTableViewDataSource("m_tableView", self.data)
end

function HeroRecruitView:cellSizeForTable(tab, idx)
	idx = idx + 1

    if self.data[idx] and self.data[idx].data and self.data[idx].data.uiType == "2" then
        return 640, 410
    end

    return 640, 270
end

function HeroRecruitView:onEnter()
	self:setTitleName(getLang("169945"))	--169945=英雄招募
	registerScriptObserver(self, self.refreshView, "HeroRecruitView:refreshView")
end

function HeroRecruitView:onExit()
	unregisterScriptObserver(self, "HeroRecruitView:refreshView")
end

-- 打开英雄殿堂
function HeroRecruitView:onClickHeroList(  )
	local view = Drequire("game.hero.NewUI_v2.HeroListView"):create(1)
	PopupViewController:addPopupInView(view)	
end

-- 打开招募之神
function HeroRecruitView:onClickHeroPointsRank()
	local view = Drequire("game.hero.NewUI_v2.HeroRecruitRankView"):create()
	PopupViewController:addPopupInView(view)	
end

-- 获取引导结点
function HeroRecruitView:getGuideNode( key )
	if key == 'AC_back' then
		return UIComponent:call("getInstance"):getProperty("m_popupReturnBtn")
	else
		local offset = 0
		for index, value in ipairs(self.data or {}) do
			local cell = self.ui.m_tableView:cellAtIndex(index - 1)
			if cell then
				local btn = cell:getGuideNode(key)
				if btn then
					self.ui.m_tableView:setContentOffset(ccp(0, offset))
					return btn
				end
				local _, height = self:cellSizeForTable(self.ui.m_tableView, index)
				offset = offset + height
			end
		end
	end
end

return HeroRecruitView