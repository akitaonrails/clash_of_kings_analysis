
local HeroManager = require("game.hero.HeroManager")

NewHeroListManager = NewHeroListManager or {}

NewHeroListEntrance = 
{
	HallOfHero = 1, -- 英雄殿堂
	Prison = 2, 	-- 英雄监狱
	Graveyard = 3, 	-- 英雄墓地
}

local column = 4 -- HeadCell列数

-- 记录上一次的参数
local _entrance = -1
local _tabIndex = -1
local _isAllInOne = false

-- 数据
local dataList = {}
local dataList2 = {}

local NewHeroList_Cell_Height = 200		-- 头像单元格的高度

-- force: 强制获取
-- entrance: 入口类型（殿堂/监狱/墓地）
-- tabIndex: 殿堂中页签索引
-- isAllInOne: 殿堂中是否将所有数据都放到一个数组里
function NewHeroListManager:getData( force, entrance, tabIndex, contentHeight, isAllInOne )
	Dprint('NewHeroListManager:getData | entrance='..entrance..' tabIndex='..tostring(tabIndex)..' contentHeight='..tostring(contentHeight)..' isAllInOne='..tostring(isAllInOne))
	if not force then
		if entrance==_entrance and tabIndex==_tabIndex and isAllInOne==_isAllInOne then
			Dprint('NewHeroListManager:getData retrun cache data')
			return dataList,dataList2
		end
	end
	
	_entrance = entrance
	_tabIndex = tabIndex
	_isAllInOne = isAllInOne

	dataList = {}
	dataList2 = {}

	function sortById(a,b)
        return tonumber(a.key) < tonumber(b.key)
    end
    function sortByObtain(a,b)
        return a.obtain==true and b.obtain==false
    end
    function sortByHeroType(a,b)
    	return a.type > b.type
    end

    local heroList = nil
    if entrance == NewHeroListEntrance.HallOfHero or entrance == NewHeroListEntrance.Graveyard then
    	heroList = HeroManager:getHeroInfo()
    elseif entrance == NewHeroListEntrance.Prison then
    	heroList = HeroManager:getPrisonerInfo()
    end
	if heroList == nil then
		Dprint("NewHeroListManager:getData fail heroList is nil")
		return
	end

	if entrance == NewHeroListEntrance.HallOfHero then
		local beforeSort = {}
		local civState = CivilizationController:getFunOpen()
		if civState then
			local curCivType = CivilizationController:getCivilizationType()
			-- 增加文明显示英雄的判断
			local curCivLevel = CivilizationController:getCurCivilizationPrestigeLevel()
			for k,v in pairs(heroList) do
				local faction = tonumber(v.faction) or 0
				local unlock = tonumber(v.reputation_level) or 0
				local beUse = 0
				if faction == 0 then
					local heroNeedPieces = string.split(tostring(v.need_pieces), ";")
					if #heroNeedPieces == 2 then
						local totalNum = tonumber(heroNeedPieces[2])
						local itemInfo = ToolController:call("getToolInfoForLua", tonumber(heroNeedPieces[1]))
						local haveNum = 0
						if itemInfo ~= nil then
							haveNum = itemInfo:call("getCNT")
						end
						if haveNum >= totalNum then
							beUse = 1
						end
					end
				else
					if faction == curCivType and curCivLevel >= unlock then
						beUse = 1
					end
				end

				beforeSort[#beforeSort + 1] = {
					key = k, 
					obtain = v.obtain, 
					type = tonumber(v.type) or 0,
					faction = tonumber(v.faction) or 0,
					unlock = unlock,
					beUse = beUse,
				}
			end

			-- 拥有的英雄的排序优化：
			-- 排序规则，优先按等级降序排列，
			-- 等级相同时，按品质降序排列（5金色、1橙色、4紫色、3蓝色、2绿色、0白色）
			-- 品质相同时按星级降序排列
			-- 星级相同按heroId排序
			local QualityMap = {
				["5"] = 1,
				["1"] = 2,
				["4"] = 3,
				["3"] = 4,
				["2"] = 5,
				["0"] = 6,
			}

			local function sortHeroLevelQualityStar(a, b)
				local ahero = heroList[a.key]
				local bhero = heroList[b.key]
				
				if not ahero then 
					ahero = {
						["level"] = 1,
						["star"] = 1,
					}
				end

				if not bhero then 
					bhero = {
						["level"] = 1,
						["star"] = 1,
					}
				end

				if ahero.level == bhero.level then
					if a.type == b.type then
						if ahero.star == bhero.star then
							if ahero.display_order == bhero.display_order then
                                return a.key < b.key
                            else
                                return atoi(ahero.display_order) > atoi(bhero.display_order)
                            end
						else
							return bhero.star < ahero.star
						end
					else
						return QualityMap[tostring(a.type)] < QualityMap[tostring(b.type)]
					end 
				else
					return bhero.level < ahero.level
				end
			end

			local function sortHeroQualityLevelStar(a, b)
				local ahero = heroList[a.key]
				local bhero = heroList[b.key]
				
				if not ahero then 
					ahero = {
						["level"] = 1,
						["star"] = 1,
					}
				end

				if not bhero then 
					bhero = {
						["level"] = 1,
						["star"] = 1,
					}
				end

				if a.type == b.type then
					if ahero.level == bhero.level then
						if ahero.star == bhero.star then
							return a.key < b.key
						else
							return bhero.star < ahero.star
						end
					else
						return bhero.level < ahero.level
					end 
				else
					return QualityMap[tostring(a.type)] < QualityMap[tostring(b.type)]
				end
			end

		    -- table.sort(beforeSort,sortById)
		    -- table.sort(beforeSort,sortByObtain)
			-- 策划排序规则：
			-- 已解锁金色英雄>已解锁普通英雄>满足解锁条件的金色英雄>满足解锁条件的普通英雄>碎片不足的>声望不足的>文明不符的
		    local function sortHeroTypeAndId(a, b)
                local ahero = heroList[a.key]
                local bhero = heroList[b.key]
                
                if ahero.display_order == bhero.display_order then
                    if a.type == b.type then
                        if ahero.star_max_level == bhero.star_max_level then
							return tonumber(a.key) < tonumber(b.key)
						else
							return tonumber(bhero.star_max_level) < tonumber(ahero.star_max_level)
						end
                    else
                        -- return a.type > b.type
                        return QualityMap[tostring(a.type)] < QualityMap[tostring(b.type)]
                    end
                else
                    return atoi(ahero.display_order) > atoi(bhero.display_order)
                end
		    end
		    table.sort(beforeSort, function (a, b)
		    		if a.obtain == true and b.obtain == true then
		    			-- 均为真的，返回类型
		    			-- if CCCommonUtilsForLua:isFunOpenByKey("hero_official_revise") then
		    			-- 	return sortHeroQualityLevelStar(a, b)
		    			-- else
		    				return sortHeroLevelQualityStar(a, b)
		    			-- end
	    			elseif a.obtain == true or b.obtain == true then
	    				return a.obtain
	    			else
	    				if a.beUse == b.beUse and a.beUse == 1 then
	    					-- 都可使用的
	    					return sortHeroTypeAndId(a, b)
	    				elseif a.beUse ~= b.beUse then
	    					-- 返回可使用的
	    					return a.beUse > b.beUse
	    				else
	    					-- 都不可使用的
	    					if a.faction == b.faction then
	    						if a.unlock == b.unlock then
	    							return sortHeroTypeAndId(a, b)
	    						else
	    							return a.unlock < b.unlock
	    						end
	    					elseif a.faction == 0 or b.faction == 0 then
	    						return a.faction == 0
	    					elseif a.faction == curCivType or b.faction == curCivType then
	    						return a.faction == curCivType
	    					else
	    						return a.faction < b.faction
	    					end
	    				end
		    		end
		    	end)
		else
			for k,v in pairs(heroList) do
				local faction = tonumber(v.faction) or 0
				if faction == 0 then
					beforeSort[#beforeSort + 1] = {key = k, obtain = v.obtain, type = tonumber(v.type) or 0}
				end
			end

		    table.sort(beforeSort,sortById)
		    table.sort(beforeSort,sortByObtain)
		end

	    for i=1,#beforeSort do
	    	local heroInfo = heroList[beforeSort[i].key]
	    	local subtype = tonumber(heroInfo.subtype) or 0
	    	if tabIndex == 0 or subtype == 0 or tabIndex == subtype then
	    		if isAllInOne then
	    			dataList[#dataList + 1] = beforeSort[i].key
	    		else
			    	if heroInfo.obtain then 	-- 已招募
			    		dataList[#dataList + 1] = beforeSort[i].key
			    	else 						-- 未招募
			    		dataList2[#dataList2 + 1] = beforeSort[i].key
			    	end
			    end
		    end
	    end

	    -- row = math.max(math.ceil(#dataList / column), math.ceil(self.ui.m_infoList:getContentSize().height / NewHeroList_Cell_Height))
	    -- MyPrint("NewHeroListView:generateData row is "..tostring(row))

	    -- if #dataList < row * column then -- 殿堂填充未解锁的格子
	    -- 	for i=#dataList + 1,row * column do
	    -- 		dataList[#dataList + 1] = "lock"
	    -- 	end
	    -- end
	elseif entrance == NewHeroListEntrance.Prison then
		local beforeSort = {}
		for k,v in pairs(heroList) do
			dataList[#dataList + 1] = k
		end
		-- dump(heroList,"cjy heroList")
		-- dump(dataList,"cjy dataList")
	    local row = math.max(math.ceil(#dataList / column), math.ceil(contentHeight / NewHeroList_Cell_Height))
	    Dprint("NewHeroListManager:getData contentHeight="..contentHeight)
	    Dprint("NewHeroListManager:getData row is "..tostring(row))

	    local buildId = FunBuildController:call("getMaxLvBuildByType", 434000)
	    local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
	    local prisonerNum = 1
	    if buildInfo ~= nil then
	        prisonerNum = buildInfo:getProperty("para1") -- 获取英雄监狱可掠夺的英雄数量
	    end

	    if #dataList < prisonerNum then -- 监狱可掠夺数量不满时填充空的格子
	    	for i=#dataList + 1,prisonerNum do
	    		dataList[#dataList + 1] = "empty"
	    	end
	    end

	    if #dataList < row * column then -- 最后再填充未解锁的格子
	    	for i=#dataList + 1,row * column do
	    		dataList[#dataList + 1] = "lock"
	    	end
	    end
	elseif entrance == NewHeroListEntrance.Graveyard then
		local beforeSort = {}
		for k,v in pairs(heroList) do
			if v.state == HeroState.Dead then
				beforeSort[#beforeSort + 1] = {key = k}
			end
		end

	    table.sort(beforeSort,sortById)

	    for i=1,#beforeSort do
	    	dataList[#dataList + 1] = beforeSort[i].key
	    end

	    local row = math.max(math.ceil(#dataList / column), math.ceil(contentHeight / NewHeroList_Cell_Height))
	    -- MyPrint("NewHeroListView:generateData row is "..tostring(row))

	    if #dataList < row * column then -- 墓地填充空的格子
	    	for i=#dataList + 1,row * column do
	    		dataList[#dataList + 1] = "empty"
	    	end
	    end
	end

	dump(dataList, "NewHeroListManager:getData dump dataList")
	return dataList,dataList2
end

return NewHeroListManager