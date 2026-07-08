-- 【英雄装备面板】
local HeroManager = require("game.hero.HeroManager")

local dataList = {}

local equipCall = nil

local equipType = 0

local heroInfo = {}
local equipPutOnFun = nil
local m_extendData = nil
local allEquipIds = {}

-------------------------------------------- HeroEquipCell Start --------------------------------------------
local HeroEquipCell = class("HeroEquipCell", function()
    return CCTableViewCell:new()
end)

function HeroEquipCell:create(param,topCell, extendData, heroId)
	--初始化界面
	-- cclog("HeroEquipCell:create %s",debug.traceback())
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = "ccbi/HeroEquipCell_v2.ccbi"
	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	self:addChild(nodeccb)
	self.ccbNode = nodeccb

	self.effectNode = cc.Node:create()
	self:addChild(self.effectNode)

	self:refresh(param,topCell, extendData, heroId)
    return self
end

function HeroEquipCell:refresh(param,topCell, extendData, heroId)
	self.effectNode:removeAllChildren()
	
	self.equipId = tostring(param)
	self.m_heroId = heroId
	self.extendData = extendData
	self.m_equipNode:setVisible(false)
	self.m_getMoreNode:setVisible(false)
	self.totalHeight = 0
	self.m_picNode:removeAllChildren()
	if self.equipId == "moreEquip" or self.equipId == "moreSuit" 
		or self.equipId == "moreLongjing"
		then
		self:updateGetMoreNode()
		self:addCellLine(3)
	else
		self:addCellLine(-10)
		self:updateEquipNode()
	end

	if topCell then
		self:addCellLine(self.totalHeight)
	end
	self:setContentSize(cc.size(640,self.totalHeight))
end

function HeroEquipCell:updateGetMoreNode()
	self.ccbNode:setPositionY(0)
	self.m_getMoreNode:setVisible(true)
	CCCommonUtilsForLua:setButtonTitle(self.m_getMoreBtn, getLang(106228))
	if self.equipId == "moreEquip" then
		local titleDialog = 0
		if equipType< 6 then
			titleDialog = 119014+equipType
		else
			titleDialog = 111664
		end
	    self.m_labelGetMore:setString(getLang("119058",getLang(tostring(titleDialog))))
    elseif self.equipId == "moreLongjing" then
    	self.m_labelGetMore:setString(getLang("111653"))
	else
		self.m_labelGetMore:setString(getLang("190017"))
	end
	self.totalHeight = self.totalHeight+self.m_touchNode:getContentSize().height
end

function HeroEquipCell:updateEquipNode()
	self.m_equipNode:setVisible(true)
	local equipInfo = EquipmentController:call("getMyEquipInfoByUuid",self.equipId)
	-- equipInfo = tolua.cast(equipInfo,"EquipmentInfo")
	if not equipInfo then
		return
	end
	local tmpNum = {}
	for i=9,1,-1 do
		table.insert(tmpNum,i)
	end
	local strengthLevel = equipInfo:call("getStrengthLevel") or 0
	--【Awen】lua装备图标
	if CCCommonUtilsForLua:isFunOpenByKey("lua_equip_icon") then
		self.m_iconBoard:setVisible(false)
		Drequire("game.equipment.EquipmentIcon"):createByNodeAndData(self.m_picNode, {eUuid=self.equipId, size=85, labelName = self.m_nameLabel, board=1})
	else
		-- equipIcon
		local equipColor = CCLoadSprite:createSprite(CCCommonUtilsForLua:call("getToolBgByColor", tonumber(equipInfo:call("getColor")))) 
		CCCommonUtilsForLua:call("setSpriteMaxSize", equipColor, 85)
		self.m_picNode:addChild(equipColor)
		--equipColor:setPosition(self.m_picNode:getContentSize().width/2,self.m_picNode:getContentSize().height/2)

		--强化属性数值提升
		local itemId = equipInfo:call("getEquipId")
		local isCanStrength = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", tostring(itemId), "isStrengthen")		
		if isCanStrength == "1" and CCCommonUtilsForLua:isFunOpenByKey("equipment_strengthen") then
			local itemId2 = equipInfo:call("getEquipId")			
			--装备强化特效
			local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/skinparticle/"
			local parNameTbl = {
				[1]={},
				[2]={"zblan_1","zblan_2","zblan_lizi"},
				[3]={"zbzi_1","zbzi_2","zbzi_lizi"},		
				[4]={"zbcheng_1","zbcheng_2","zbcheng_lizi"},
				[5]={"zbjin_1","zbjin_2","zbjin_lizi"}
			}
			local path_plist
			local path_lizi
			local isUpPic = false
			local color = equipInfo:call("getColor")
			if color >= 2 then
				if strengthLevel >= 7 then
					path_plist = rootPath..parNameTbl[color][1]..".plist"					
				end
		
				if strengthLevel >= 10 then
					path_plist = rootPath..parNameTbl[color][2]..".plist"	
					path_lizi = rootPath..parNameTbl[color][3]..".plist"	
					isUpPic = true
				end
			end  
			local particle1 = ParticleController:call("createParticleForLua", path_plist)
			local particle2 = ParticleController:call("createParticleForLua", path_lizi)
			if particle1 then
				particle1:setScale(0.8)
				self.m_picNode:addChild(particle1)
			end
			if particle2 then
				particle2:setScale(0.8)
				if isUpPic then
					self.m_picNode:addChild(particle2,25)
				else
					self.m_picNode:addChild(particle2)
				end
			end		
		end

		local pic = CCCommonUtilsForLua:call("getIcon", tostring(equipInfo:call("getEquipId")))
		local picStr = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_EQUIP)
		self.m_picNode:addChild(picStr)
		CCCommonUtilsForLua:call("setSpriteMaxSize", picStr, 85)


		local nameStr = getLang(tostring(equipInfo:call("getName")))
		if strengthLevel > 0 and CCCommonUtilsForLua:isFunOpenByKey("equipment_strengthen") then
			nameStr = nameStr.."+"..strengthLevel
		end
		self.m_nameLabel:setString(nameStr)
	end

	--【Awen】宝石buff
	if CCCommonUtilsForLua:isFunOpenByKey("gem") then
		local _data = require("game.equipment.gem.EquipmentGemController").getInstance():getGemEffectByUuid(equipInfo:call("getGems"))
		for i = #_data, 1, -1 do
			local lblColor = cc.c3b(169,132,71)
			local labelHeight = self:addLabel(getLang(_data[i].dialog),18,lblColor,cc.p(50, self.totalHeight),cc.p(0,0))
			local valueShow = "+" .. _data[i].value
			self:addLabel(valueShow,18,lblColor,cc.p(600, self.totalHeight),cc.p(1,0))
			self.totalHeight = self.totalHeight + labelHeight + 3
		end
	end
	-- BUFF
	local showDias = equipInfo:getProperty("showDias")
	local extraCount = equipInfo:getProperty("extraCount")
	for i,v in ipairs(tmpNum) do
		if showDias[v] ~= nil then
			local lblColor = cc.c3b(169,132,71)
			if v > extraCount and extraCount > 0 then
				lblColor = cc.c3b(66, 156, 224)
			end
			local labelHeight = self:addLabel(getLang(tostring(showDias[v])),18,lblColor,cc.p(50, self.totalHeight),cc.p(0,0))
			local valueShow = tostring(equipInfo:call("getBuffStr",v,strengthLevel))
			self:addLabel(valueShow,18,lblColor,cc.p(600, self.totalHeight),cc.p(1,0))
			self.totalHeight = self.totalHeight + labelHeight + 3
		end
	end


	self.ccbNode:setPositionY(self.totalHeight)
	self.totalHeight = self.totalHeight+self.m_touchNode:getContentSize().height

	local quality = equipInfo:call("getColor")
	local lblColor = cc.c3b(199,190,179)
	if quality == 1 then
		lblColor = cc.c3b(86,229,120)
	elseif quality == 2 then
		lblColor = cc.c3b(69,153,248)
	elseif quality == 3 then
		lblColor = cc.c3b(175,73,234)
	elseif quality == 4 then
		lblColor = cc.c3b(232,119,31)
	elseif quality == 5 then
		lblColor = cc.c3b(237,213,56)
	end
	self.m_nameLabel:setColor(lblColor)

	local needLevel = tonumber(equipInfo:call("getLevel"))
	self.m_lvLabel:setString(getLang("102203")..tostring(needLevel))
	self.m_lvLabel:setColor(cc.c3b(22,179,1))
	self.m_putOnBtn:setEnabled(true)
	self.m_descLabel:setString("")
	local power = EquipmentController:call("getInstance"):call("getEquipPowerByUuid", self.equipId)
	self.m_powerLabel:setString(CC_CMDITOA(power))
	
	if tonumber(needLevel) > tonumber(heroInfo.level) then
		self.m_lvLabel:setColor(cc.c3b(223,0,0))
		-- self.m_descLabel:setString(getLang("169705"))

		self.m_putOnBtn:setEnabled(false)
	else
	 	if self.extendData and self.extendData[self.equipId] then
	 		-- 使用额外数据显示
	 		local equipData = self.extendData[self.equipId]
	 		if equipData.m_on then
	 			if equipData.m_heroId == SettingListPlayerId then
	 				-- 领主穿戴
		        	local onwerName = getLang("169702")
		        	self.m_descLabel:setString(onwerName)
		        else
		        	local onwerName = CCCommonUtilsForLua:call("getPropById", equipData.m_heroId,"title")
		        	self.m_descLabel:setString(getLang(onwerName))
		        end
	 		end
	 		if equipData.isHero and heroInfo.id == SettingListPlayerId then
				self.m_putOnBtn:setEnabled(false)
	 		end
		else
			equipInfo = EquipmentController:call("getMyEquipInfoByUuid",self.equipId)
		 	equipInfo = tolua.cast(equipInfo,"MyEquipmentInfo")
		 	if equipInfo:call("getBeOn") == true then
		        if equipInfo:call("getHeroId") and tostring(equipInfo:call("getHeroId")) ~= "" and math.tonumber(equipInfo:call("getHeroId")) ~= 0 then
		        	local onwerName = CCCommonUtilsForLua:call("getPropById", equipInfo:call("getHeroId"),"title")
		        	self.m_descLabel:setString(getLang(onwerName))
		        else	        	
		        	local onwerName = getLang("169702")
		        	self.m_descLabel:setString(onwerName)
		        end   
		 	end
		end
	end
	if equipInfo:call("getBeOn") and equipInfo:call("getHeroId") == self.m_heroId then
		CCCommonUtilsForLua:setButtonTitle(self.m_putOnBtn, getLang("119003")) 
	else
		CCCommonUtilsForLua:setButtonTitle(self.m_putOnBtn, getLang("119002")) 
	end

	if CCCommonUtilsForLua:isFunOpenByKey("suit") and equipInfo:call("isSuitEquip") then
		self.m_suitBtn:setVisible(true)
	else
		self.m_suitBtn:setVisible(false)
	end

	local sBtn = self.m_equipStrengthBtn
	if sBtn then
		local openStrength = CCCommonUtilsForLua:isFunOpenByKey("equipment_strengthen")
		sBtn:setVisible(openStrength)
		sBtn:removeAllChildren()
		local spr,isDefault = getSafeSprite("icon_equip_strength.png","IronIngot_Hammer.png")
		if spr then
			spr:setPosition(cc.p(30, 30))
			spr:setScale(isDefault and 1 or 0.28)
			sBtn:addChild(spr)
		end
	end
end

function HeroEquipCell:onClickSuitBtn()
	local equipInfo = EquipmentController:call("getMyEquipInfoByUuid", self.equipId)
	equipInfo = tolua.cast(equipInfo, "MyEquipmentInfo")	
	if equipInfo:call("isSuitEquip") then
		local heroId = equipInfo:call("getHeroId")
		local isBeOn = equipInfo:call("getBeOn")
		--现在的bug是：如果一件装备没有穿在领主或者英雄身上，在套装界面区别不出是否是领主身上的套装，因为heroId都是空，因此我们判断如果是没有穿的装备，传当前heroId
		if (not isBeOn) and heroId == "" then
			heroId = self.m_heroId
		end
		EquipmentController:openSuitDetail(equipInfo:call("getSuitId"), heroId)
	end
end

function HeroEquipCell:onClickGem()
	local data = { ["eUuid"] = self.equipId, ["allEquipIds"] = table.concat(allEquipIds, ":") }
	require("game.equipment.gem.EquipmentGemController").getInstance():openEquipInfoView(data)
end

function HeroEquipCell:onClickEquipStrength()
	-- cclog("onClickEquipStrength....")
	local uuid = self.equipId
	local view = Drequire("game.equipment.EquipmentUpgrade.EquipmentStrengthView"):create(uuid)
	PopupViewController:addPopupView(view)
end

function HeroEquipCell:onPutOnClick()
	MyPrint("HeroEquipCell:onPutOnClick")
	local equipInfo = EquipmentController:call("getMyEquipInfoByUuid", self.equipId)
	if equipInfo:call("getHeroId") == self.m_heroId then
	    EquipmentController:call("startTakeOffEquipment", tostring(self.equipId), tostring(self.m_heroId))
	else
		if equipPutOnFun then
			equipPutOnFun(self.equipId)
			return
		end

		if not CCCommonUtilsForLua:isFunOpenByKey("general_station_equip") and heroInfo.state == HeroState.Garrison then	--驻扎状态英雄提前判断	
	        LuaController:flyHint("", "", getLang("169735"))
	        return
		end
		local function confirmFunc()
		    if equipCall ~= nil then
				equipCall(self.equipId)
			end
		end
		local equipInfo = EquipmentController:call("getMyEquipInfoByUuid",self.equipId)
	 	equipInfo = tolua.cast(equipInfo,"MyEquipmentInfo")
	 	if equipInfo:call("getBeOn") == true then 
	        if equipInfo:call("getHeroId") and tostring(equipInfo:call("getHeroId")) ~= "" and tonumber(equipInfo:call("getHeroId")) ~= 0 then
				local heroList = HeroManager.getHeroInfo()
			    local heroInfo = heroList[equipInfo:call("getHeroId")]
	        	if not CCCommonUtilsForLua:isFunOpenByKey("general_station_equip") and heroInfo.state == HeroState.Garrison then	--驻扎状态英雄提前判断	
			        LuaController:flyHint("", "", getLang("169736"))
			        return
				end
	        	local onwerName = CCCommonUtilsForLua:call("getPropById", equipInfo:call("getHeroId"),"title")
				local dialog = YesNoDialog:show(getLang("169703",getLang(onwerName)), confirmFunc)
					dialog:call("showCancelButton");
			else
				local dialog = YesNoDialog:show(getLang("169703",getLang("169702")), confirmFunc)
					dialog:call("showCancelButton");
	        end  
	    else
	    	if equipCall ~= nil then
				equipCall(self.equipId)
			end
	    end
	end

	
    	
end 

function HeroEquipCell:onGetMoreClick()
	if self.equipId == "moreLongjing" then
	    local dict = CCDictionary:create()
	    dict:setObject(CCString:create("EquipLongjingView"), "name")
	    LuaController:call("openPopViewInLua", dict)
		return
	end

	local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_FORGE)    
	if buildId and tonumber(buildId) == 0 then
        --没有铁匠铺
        LuaController:flyHint("", "", getLang("106225"))
        return
    end
    local forge_qid = QueueController:call("getMinTimeQidByType",QueueType.TYPE_BUILDING,tostring(buildId))
    if forge_qid ~= QID_MAX then
        --铁匠铺在升级
        YesNoDialog:show(getLang("119975"))
        return
    end
	if self.equipId == "moreEquip" then
		local dict = CCDictionary:create()
	    dict:setObject(CCString:create("EquipmentListView"), "name")
	    dict:setObject(CCString:create(tostring(equipType)), "site")
	    LuaController:call("openPopViewInLua", dict)
	else
	    local dict = CCDictionary:create()
	    dict:setObject(CCString:create("SuitListView"), "name")
	    LuaController:call("openPopViewInLua", dict)
	end	
end 



function HeroEquipCell:addCellLine(posY)
    local line = CCLoadSprite:call("createScale9Sprite", "DEC_fengexian02.png") 
    line:setContentSize(cc.size(580,4)) 
    self.effectNode:addChild(line)
    line:setOpacity(120)
    line:setAnchorPoint(0.5,0.5)
    local winSize = cc.Director:getInstance():getIFWinSize()
    line:setPosition(winSize.width/2,tonumber(posY))
    if CCCommonUtilsForLua:isIosAndroidPad() then
    	line:setAnchorPoint(cc.p(0,0))
    	line:setPositionX(30)
    end
end

function HeroEquipCell:addLabel(labelText,fontSize,color3b,pos,aPoint)
	local label = cc.Label:createWithSystemFont(labelText, "Helvetica", fontSize)
	label:setColor(color3b)
	label:setAnchorPoint(aPoint)
	self.effectNode:addChild(label)
	label:setPosition(pos)
	return label:getContentSize().height
end


-------------------------------------------- HeroEquipCell End --------------------------------------------

local cacheHeroId = ""

local HeroEquipPanel = class("HeroEquipPanel", function()
        return cc.Layer:create() 
    end
)
HeroEquipPanel.__index = HeroEquipPanel


function HeroEquipPanel:create(param)
	local panel = HeroEquipPanel.new()
	if panel:initView(param) == false then
		return nil
	end
  	return panel
end

function HeroEquipPanel:initView(param)
	MyPrint("HeroEquipPanel:initView")
	dump(param, "param")
	self.m_heroId = param.heroId	
	cacheHeroId = param.heroId
	local heroList = HeroManager.getHeroInfo()
    heroInfo = heroList[self.m_heroId]

    -- 额外传输的数据，用于模拟穿戴使用
    m_extendData = param.extendData
    equipPutOnFun = param.equipPutOnFun
	if m_extendData and self.m_heroId == SettingListPlayerId then
		-- 因领主无法从英雄数据获取，模拟等级数据
		heroInfo = {}
	    -- local t = GlobalData:call("shared")
	    heroInfo.id = SettingListPlayerId
		heroInfo.level = tonumber(GlobalData:call("getPlayerInfo"):getProperty("level"))
	elseif heroInfo == nil then
		return
	end

	registerNodeEventHandler(self)

    local baseNode = param.baseNode
    equipType = tonumber(param.equipType)
    equipCall = param.equipCall
    self:setContentSize(baseNode:getContentSize())
    self.m_tableView = nil
    self:initTableView()
    self:refreshView()
    return true
end

function HeroEquipPanel:onEnter()
	local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(function (  )
        -- cclog("handler.... %s",debug.traceback())
        self:refreshView()
    end)

	CCSafeNotificationCenter:registerScriptObserver(self, handler, "equip.strength.done")
	-- dump(" HeroEquipPanel onEnter ~~~~~")
end
function HeroEquipPanel:onExit()
	-- dump(" HeroEquipPanel onExit ~~~~~")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "equip.strength.done")
end

function HeroEquipPanel:refreshView() 
	MyPrint("HeroEquipPanel:refreshView")
	dataList={}
	MyPrint("m_extendData", m_extendData)
	if m_extendData then
		for key, equipInfo in pairs(m_extendData) do
			if equipInfo.m_on and equipInfo.m_heroId == self.m_heroId then
			else
				dataList[#dataList+1] = key
			end
		end

		table.sort(dataList, function (a, b)
			local equipA = m_extendData[a]
			local equipB = m_extendData[b]
			if equipA.isSuit  == equipB.isSuit then
				-- 是否是套装 相同，则取坯子顺序
				local aShowType = equipA.equipData:call("getShowType")
				local bShowType = equipB.equipData:call("getShowType")
				if aShowType ~= "no" then
					aShowType = "1"
				end
				if bShowType ~= "no" then
					bShowType = "1"
				end

				if  aShowType == bShowType then --true or
					if equipA.level == equipB.level then
						return equipA.equipData:call("getColor") > equipB.equipData:call("getColor")
					else
						return equipA.level > equipB.level
					end
				else
					return aShowType ~= "no"
				end
			else
				-- 套装状态不同，则取套装的在前
				return equipA.isSuit
			end
		end)
	else
	    local equipData = EquipmentController:call("FindEquipmentsByType",equipType)
        local tt = {}
        local tempEquipData = {}
	    for i,v in ipairs(equipData) do
	    	local equipInfo = EquipmentController:call("getMyEquipInfoByUuid",tostring(v))
			equipInfo = tolua.cast(equipInfo,"MyEquipmentInfo")
			-- if not (equipInfo:call("getBeOn") == true and equipInfo:call("getHeroId") == self.m_heroId) then
				if tonumber(equipInfo:call("getUniversal")) ~= 1 then
                    dataList[#dataList + 1] = v
                    
                    equipInfo.m_level = equipInfo:call("getLevel")
                    equipInfo.m_color = equipInfo:call("getColor")
                    equipInfo.m_isOn = equipInfo:call("getBeOn")
                    equipInfo.m_heroId = equipInfo:call("getHeroId")
                    equipInfo.m_strengthLevel = equipInfo:call("getStrengthLevel")
                    tempEquipData[tostring(v)] = equipInfo
				end
			-- end
			for i=1,#tt do
				dataList[#dataList + 1] = tt[i]
            end
	    end

        -- 排序优化，去除重复计算
		table.sort(dataList, function (equipIdA, equipIdB)
			local equipInfoA = tempEquipData[equipIdA]
			local equipInfoB = tempEquipData[equipIdB]

			local equipIsOnSelfA = equipInfoA.m_isOn and equipInfoA.m_heroId == self.m_heroId
			local equipIsOnSelfB = equipInfoB.m_isOn and equipInfoB.m_heroId == self.m_heroId
			if equipIsOnSelfA ~= equipIsOnSelfB then 
				return equipIsOnSelfA and not equipIsOnSelfB
            else  
                local equipLevelA = equipInfoA.m_level
                local equipLevelB = equipInfoB.m_level

                local equipUsableA = equipLevelA <= heroInfo.level
                local equipUsableB = equipLevelB <= heroInfo.level

				if equipUsableA ~= equipUsableB then
					return equipUsableA and not equipUsableB -- 可穿戴的在前
				else
					local equipBeOnA = equipInfoA.m_isOn
					local equipBeOnB = equipInfoB.m_isOn

					if equipUsableA and equipUsableB and equipBeOnA ~= equipBeOnB then
						return not equipBeOnA and equipBeOnB -- 可穿戴中未穿戴的在前
					else
						if equipLevelA ~= equipLevelB then
							return equipLevelA > equipLevelB -- 等级高的在前
						else
							local equipQualityA = equipInfoA.m_color
							local equipQualityB = equipInfoB.m_color

                            if equipQualityA == equipQualityB then
                                return equipInfoA.m_strengthLevel > equipInfoB.m_strengthLevel
                            else
                                return equipQualityA > equipQualityB -- 品质高的在前
                            end
						end
					end
				end
			end
		end)

	end

	allEquipIds = clone(dataList)

	if equipType == 7 then
		table.insert(dataList,"moreLongjing")
	else
	    table.insert(dataList,"moreEquip")
		table.insert(dataList,"moreSuit")
	end
	-- dump(dataList, " dataList is: ")
    self.m_tableView:reloadData()
end

function HeroEquipPanel:initTableView()
	if self.m_tableView ~= nil then
		self.m_tableView:removeFromParent()
	end
	self.m_tableView = cc.TableView:create(self:getContentSize())
	self:addChild(self.m_tableView)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(HeroEquipPanel.scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)
    self.m_tableView:registerScriptHandler(HeroEquipPanel.tableCellTouched,cc.TABLECELL_TOUCHED)
    self.m_tableView:registerScriptHandler(HeroEquipPanel.cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(HeroEquipPanel.tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(HeroEquipPanel.numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
end

function HeroEquipPanel.scrollViewDidScroll(view)
end

function HeroEquipPanel.tableCellTouched(tab,cell)
end

function HeroEquipPanel.cellSizeForTable(tab,idx)
	local dataId = dataList[idx+1]
	if idx>table.getn(dataList) then
		return 0,0
	end
	if dataId == "moreEquip" or dataId == "moreSuit" or dataId == "moreLongjing" then
		return 640,150
	else

		local equipInfo = EquipmentController:call("getMyEquipInfoByUuid", dataId)
		local showDias = equipInfo:getProperty("showDias")
		if showDias then
			local height = 148 + 23 * #showDias
			--【Awen】装备宝石
			if CCCommonUtilsForLua:isFunOpenByKey("gem") then
				local _gemStr = equipInfo:call("getGems")
				if string.len(_gemStr) > 0 then
					local _gemArray = string.split(_gemStr, ";")
					height = height + 23 * #_gemArray
				end
			end
			return 640, height
		else
			return 640,240
		end
	end
end

function HeroEquipPanel.tableCellAtIndex(tab, idx)
	local cell = tab:dequeueCell()
	local topCell = idx==0
	if not cell then
		local equipCell = HeroEquipCell.new()
		cell = equipCell:create(dataList[idx+1],topCell, m_extendData, cacheHeroId)
	else
		cell:refresh(dataList[idx+1],topCell, m_extendData, cacheHeroId)
	end
	-- cell.m_heroId = cacheHeroId
	return cell
end

function HeroEquipPanel.numberOfCellsInTableView(tab)
  return table.getn(dataList)
end

return HeroEquipPanel
