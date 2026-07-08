--[[ 
	英雄多卡池招募：预览类
	2021.5.11	Awen
 ]]
local HeroRecruitPreviewDialog = class("HeroRecruitPreviewDialog", function() return PopupBaseView:create() end)
HeroRecruitPreviewDialog.__index = HeroRecruitPreviewDialog

function HeroRecruitPreviewDialog.create(pools)
	CCLoadSprite:call("doResourceByCommonIndex", 3, true)
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")

	local view = HeroRecruitPreviewDialog.new()
	Drequire("game.hero.recruit.HeroRecruitPreviewDialog_ui"):create(view, 0)

	view:initView(pools)
	return view
end

function HeroRecruitPreviewDialog:initView(pools)
    registerTouchHandler(self)
	self.ui.m_labelTitle:setString(getLang("169941"))     -- 奖池预览

	local dataHero = {}
	local dataGoods = {}
	local poolList = {}
     
	local  poolsArr =  string.splitNSep(pools, ";")
	 
	self.maxRate = 0

	--self.maxRate = (#poolsArr)  *  10000;
	
	for i,v in ipairs(poolsArr or {}) do
		poolList[v] = true
	
	end 
    
	for k,v in pairs(CCCommonUtilsForLua:getGroupByKey("general_draw_new_sub") or {}) do
		if poolList[v.poolId] then
			self.maxRate =   self.maxRate + tonumber(v.rate) 
		end 
	end 



	for k,v in pairs(CCCommonUtilsForLua:getGroupByKey("general_draw_new_sub") or {}) do
		if poolList[v.poolId] then
		
			v.maxRate = self.maxRate
			if v.type == "1" then
				local rate = dataHero[v.itemId] and tonumber(dataHero[v.itemId].rate)  or  0
				v.rate = tostring(tonumber(rate) + tonumber(v.rate or 0)) 

				dataHero[v.itemId] = v
			elseif v.type == "2" then
				local rate = dataGoods[v.itemId] and tonumber(dataGoods[v.itemId].rate)  or  0
				v.rate = tostring(tonumber(rate) + tonumber(v.rate or 0)) 
				dataGoods[v.itemId] = v
			end
		end
	end

	local dataHero2 = {}
	for _,v in pairs(dataHero or {}) do
		table.insert(dataHero2, v)
	end

	local heroColor = {0, 4, 1, 2, 3, 5}
	table.sort(dataHero2, function (a, b)
		local heroInfo_a = HeroManager.getHeroInfoById(a.itemId)
		local heroInfo_b = HeroManager.getHeroInfoById(b.itemId)
		if heroInfo_a and heroInfo_b then
			local color_a = heroColor[atoi(heroInfo_a.type) + 1]
			local color_b = heroColor[atoi(heroInfo_b.type) + 1]
			return color_a > color_b
		end
		return false
	end)

	local dataGoods2 = {}
	for _,v in pairs(dataGoods or {}) do
		table.insert(dataGoods2, v)
	end
	table.sort(dataGoods2, function (a, b)
		local color_a = CCCommonUtilsForLua:call("getPropByIdGroup","goods",a.itemId,"color")
		local color_b = CCCommonUtilsForLua:call("getPropByIdGroup","goods",b.itemId,"color")
		return atoi(color_a) > atoi(color_b)
	end)

	self.data = {}
	if table.isNilOrEmpty(dataHero2) == false then
		table.insert(self.data, {type = 0, title = '169951'})	-- 169951=英雄奖励
		self:addData(self.data, dataHero2)
	end

	if table.isNilOrEmpty(dataGoods2) == false then
		table.insert(self.data, {type = 0, title = '169952'})	-- 169952=道具奖励
		self:addData(self.data, dataGoods2)
	end

    self.ui:setTableViewDataSource("m_tableView", self.data)
end

function HeroRecruitPreviewDialog:addData(data1, data2)
	local size = #data2
	for i = 1, size, 3 do
		local data = {}
		for j = i, i + 2 do
			if j <= size then
				table.insert(data, data2[j])
			end
		end
		table.insert(data1, {type = 1, data = data})
	end
end

function HeroRecruitPreviewDialog:cellSizeForTable(tab, idx)
	idx = idx + 1
    if self.data[idx] and self.data[idx].type == 0 then
        return 540, 60
    end

    return 540, 170
end

function HeroRecruitPreviewDialog:onEnter()
	registerScriptObserver(self, self.onCloseBtnClick, "HeroRecruitPreviewDialog:onCloseBtnClick")
end

function HeroRecruitPreviewDialog:onExit()
	unregisterScriptObserver(self, "HeroRecruitPreviewDialog:onCloseBtnClick")
end

function HeroRecruitPreviewDialog:onCloseBtnClick()
	PopupViewController:call("removePopupView", self)
end

function HeroRecruitPreviewDialog:onTouchBegan(x, y)
    self.touchX = x
    self.touchY = y
    if isTouchInsideVis(self.ui.m_sprBg, x, y) then
        return false
    end
    return true
end

function HeroRecruitPreviewDialog:onTouchMoved(x, y)
end

function HeroRecruitPreviewDialog:onTouchEnded(x, y)
    if not isTouchInsideVis(self.ui.m_sprBg, x, y) and not isTouchInsideVis(self.ui.m_sprBg, self.touchX, self.touchY) then
        self:onCloseBtnClick()
    end
end
return HeroRecruitPreviewDialog