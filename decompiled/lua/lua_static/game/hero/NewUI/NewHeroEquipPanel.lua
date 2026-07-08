-- setup by lixiaoming

-- package.loaded["game.hero.HeroManager"] = nil
local HeroManager = require("game.hero.HeroManager")

local dataList = {}

local equipCall = nil

local equipType = 0

local heroInfo = {}
local equipPutOnFun = nil
local m_extendData = nil

-------------------------------------------- HeroEquipCell Start --------------------------------------------
local HeroEquipCell = class("HeroEquipCell", function()
    return CCTableViewCell:new()
end)

function HeroEquipCell:create(param,topCell, extendData)
	--初始化界面
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = "ccbi/HeroEquipCell.ccbi"
	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	self:addChild(nodeccb)
	self.ccbNode = nodeccb

	self.effectNode = cc.Node:create()
	self:addChild(self.effectNode)

	self:refresh(param,topCell, extendData)
    return self
end

function HeroEquipCell:refresh(param,topCell, extendData)
	self.effectNode:removeAllChildren()
	
	self.equipId = tostring(param)
	self.extendData = extendData
	self.m_equipNode:setVisible(false)
	self.m_getMoreNode:setVisible(false)
	self.totalHeight = 0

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
	self.m_suitBtn:setVisible(false)
end

function HeroEquipCell:updateGetMoreNode()
	-- body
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
	-- body
	self.m_equipNode:setVisible(true)
	local equipInfo = EquipmentController:call("getMyEquipInfoByUuid",self.equipId)
	-- equipInfo = tolua.cast(equipInfo,"EquipmentInfo")

	-- BUFF
	local showDias = equipInfo:getProperty("showDias")
	--强化属性数值提升
	local itemId = equipInfo:call("getEquipId")
	local isCanStrength = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", tostring(itemId), "isStrengthen")
	local strengthLevel = 0
	if isCanStrength == "1" and CCCommonUtilsForLua:isFunOpenByKey("equipment_strengthen") then
		strengthLevel = equipInfo:call("getStrengthLevel") or 0
	end

	--随机属性数量
	local randomCount = #showDias - equipInfo:getProperty("extraCount")
	randomCount = randomCount < 0 and 0 or randomCount

	--retrofit
	local retrofitCtr = EquipRetrofitController:getInstance()
	local open = retrofitCtr:isOpenRetrofit()
	open = open and equipInfo:call('getRetrofit')
	if open then
		local retrofitModel = retrofitCtr:getRetrofitModel()
		local attributes = retrofitModel:getRetrofitAttributes(equipInfo:call('getRetrofitAttrStr'), equipInfo:call('getEquipId'))
		for i,v in ipairs(attributes) do
			if v.effectId ~= '0' then
				local name = table.concat({'Lv', v.lv, getLang(v.effectCfg.desc)}, '')
				local value = DataController.LuaEffectController:getEffectFormatStr(v.effectCfg.effect, v.value)
				local _color = cc.c3b(236,220,170)
				local labelHeight = self:addLabel(name,18,_color,cc.p(50, self.totalHeight))
				self:addLabel(value,18,_color,cc.p(550, self.totalHeight))
				self.totalHeight = self.totalHeight + labelHeight + 3
			end
		end
	end

	--【Awen】宝石buff
	if CCCommonUtilsForLua:isFunOpenByKey("gem") then
		local _data = require("game.equipment.gem.EquipmentGemController").getInstance():getGemEffectByUuid(equipInfo:call("getGems"))
		for i = #_data, 1, -1 do
			local _color = cc.c3b(236,220,170)
			local labelHeight = self:addLabel(getLang(_data[i].dialog),18,_color,cc.p(50, self.totalHeight))
			local valueShow = _data[i].value
			self:addLabel(valueShow,18,_color,cc.p(550, self.totalHeight))
			if _data[i].icon then
				local icon = CCLoadSprite:createSprite(string.format("%s.png", _data[i].icon))
				CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 25)
				icon:setPosition(40, 10+self.totalHeight)
				self.effectNode:addChild(icon)
			end
			self.totalHeight = self.totalHeight + labelHeight + 3
		end
	end

	local index = 0
	for v = 9, 1, -1 do
		if showDias[v] ~= nil then
			index = index + 1
			local color = index > randomCount and cc.c3b(236,220,170) or cc.c3b(0,255,255)
			local labelHeight = self:addLabel(getLang(tostring(showDias[v])),18,color,cc.p(50, self.totalHeight))
			-- local labelHeight = self:addLabel(getLang(tostring(showDias[v])),18,cc.c3b(202,150,93),cc.p(50, self.totalHeight))
			local valueShow = tostring(equipInfo:call("getBuffStr",v,strengthLevel))
			-- self:addLabel(valueShow,18,cc.c3b(22, 179, 1),cc.p(550, self.totalHeight))
			self:addLabel(valueShow,18,color,cc.p(550, self.totalHeight))
			self.totalHeight = self.totalHeight + labelHeight + 3
		end
	end
	self.ccbNode:setPositionY(self.totalHeight)
	self.totalHeight = self.totalHeight+self.m_touchNode:getContentSize().height
	
	--【Awen】lua装备图标
	if CCCommonUtilsForLua:isFunOpenByKey("lua_equip_icon") then
		self.m_nodeIcon:removeAllChildren()
		local suitStone = {x = 90, y = -42, scale = 0.8, layout = "left"}
		Drequire("game.equipment.EquipmentIcon"):createByNodeAndData(self.m_nodeIcon, {eUuid=self.equipId, size=100, labelName=self.m_nameLabel, suitStone = suitStone})
	else
		-- equipIcon
		local equipColor = CCLoadSprite:createSprite(CCCommonUtilsForLua:call("getToolBgByColor", tonumber(equipInfo:call("getColor")))) 
		self.m_picNode:addChild(equipColor)
		equipColor:setPosition(self.m_picNode:getContentSize().width/2,self.m_picNode:getContentSize().height/2)

		local pic = CCCommonUtilsForLua:call("getIcon", tostring(equipInfo:call("getEquipId")))
		local picStr = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_EQUIP)
		self.m_picNode:addChild(picStr)
		CCCommonUtilsForLua:call("setSpriteMaxSize", picStr, 100)
		picStr:setPosition(self.m_picNode:getContentSize().width/2,self.m_picNode:getContentSize().height/2)

		local equipName = getLang(tostring(equipInfo:call("getName")))
		if strengthLevel > 0 then
			equipName = equipName .. "+" .. strengthLevel
		end
		self.m_nameLabel:setString(equipName)
	end
	
	local needLevel = tonumber(equipInfo:call("getLevel"))
	self.m_lvLabel:setString(getLang("102203")..tostring(needLevel))
	self.m_lvLabel:setColor(cc.c3b(132,233,170))
	-- self.m_lvLabel:setColor(cc.c3b(22,179,1))
	self.m_putOnBtn:setEnabled(true)
	self.m_descLabel:setString("")
	if tonumber(needLevel) > tonumber(heroInfo.level) then
		self.m_lvLabel:setColor(cc.c3b(223,0,0))
		self.m_descLabel:setString(getLang("169705"))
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
				if QuickEquipmentController.getInstance():getUserOneKeyChangeSetting() then
					self.m_putOnBtn:setEnabled(true) --新的一键换装开了后，英雄装备可以替换
				else
					self.m_putOnBtn:setEnabled(false)
                end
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
	CCCommonUtilsForLua:setButtonTitle(self.m_putOnBtn, getLang("119002")) 	
end


function HeroEquipCell:onPutOnClick()
	MyPrint("HeroEquipCell:onPutOnClick")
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

function HeroEquipCell:onClickSuitBtn( )
	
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
		-- local dict = CCDictionary:create()
	    -- dict:setObject(CCString:create("EquipmentListView"), "name")
	    -- dict:setObject(CCString:create(tostring(equipType)), "site")
	    -- LuaController:call("openPopViewInLua", dict)
		local forgeControl = require('game.equipment.newUI.forge.EquipForgeController'):getInstance()
		if forgeControl:isOpen() then
			-- 跳转新的锻造
			forgeControl:openMainView()
		end
	else
	    -- local dict = CCDictionary:create()
	    -- dict:setObject(CCString:create("SuitListView"), "name")
	    -- LuaController:call("openPopViewInLua", dict)
		local forgeControl = require('game.equipment.newUI.forge.EquipForgeController'):getInstance()
		if forgeControl:isOpen() then
			-- 跳转新的锻造
			forgeControl:openMainView()
		end
	end	
end 



function HeroEquipCell:addCellLine(posY)
    local line = CCLoadSprite:call("createScale9Sprite", "DEC_fengexian02.png") 
    line:setContentSize(cc.size(600,2)) 
    self.effectNode:addChild(line)
    line:setAnchorPoint(0.5,0.5)
    local winSize = cc.Director:getInstance():getIFWinSize()
    line:setPosition(winSize.width/2,tonumber(posY))
    if CCCommonUtilsForLua:isIosAndroidPad() then
    	line:setAnchorPoint(cc.p(0,0))
    	line:setPositionX(0)
    end
end

function HeroEquipCell:addLabel(labelText,fontSize,color3b,pos)
	local label = cc.Label:createWithSystemFont(labelText, "Helvetica", fontSize)
	label:setColor(color3b)
	label:setAnchorPoint(0,0)
	self.effectNode:addChild(label)
	label:setPosition(pos)
	return label:getContentSize().height
end


-------------------------------------------- HeroEquipCell End --------------------------------------------

local cacheHeroId = ""

local NewHeroEquipPanel = class("NewHeroEquipPanel", function()
        return cc.Layer:create() 
    end
)
NewHeroEquipPanel.__index = NewHeroEquipPanel


function NewHeroEquipPanel:create(param)
	local panel = NewHeroEquipPanel.new()
	if panel:initView(param) == false then
		return nil
	end
  	return panel
end

function NewHeroEquipPanel:initView(param)
	MyPrint("NewHeroEquipPanel:initView")
	-- dump(param, "param")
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

    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)

    local baseNode = param.baseNode
    equipType = tonumber(param.equipType)
    equipCall = param.equipCall
    self:setContentSize(baseNode:getContentSize())
    self.m_tableView = nil
    self:initTableView()
    self:refreshView()
    return true
end

function NewHeroEquipPanel:onEnter()
	-- dump(" NewHeroEquipPanel onEnter ~~~~~")
end
function NewHeroEquipPanel:onExit()
	-- dump(" NewHeroEquipPanel onExit ~~~~~")
end

function NewHeroEquipPanel:refreshView()
	-- MyPrint("NewHeroEquipPanel:refreshView")
	dataList={}
	-- MyPrint("m_extendData", m_extendData)
	if m_extendData then
        for key, equipInfo in pairs(m_extendData) do
            -- 初始化数据放在这，防止数据变化后不会更新
            local equipData = equipInfo.equipData
            equipData.m_showType = equipData:call("getShowType")
            equipData.m_color    = equipData:call("getColor")
            equipData.m_strengthLevel = equipData:call("getStrengthLevel")
			if equipInfo.m_on and equipInfo.m_heroId == self.m_heroId then

			--如果是领主配置的话不显示英雄专属装备
			elseif equipInfo.isHero and self.m_heroId == SettingListPlayerId then

			else
				dataList[#dataList+1] = key
			end
		end

        -- 排序优化，去除重复计算，可以减少90%的排序时间
		table.sort(dataList, function (a, b)
			local equipA = m_extendData[a]
            local equipB = m_extendData[b]
            local equipDataA = equipA.equipData
            local equipDataB = equipB.equipData
			local heroLevel = heroInfo.level
			if equipA.level >  heroLevel and  equipB.level <= heroLevel then
				return false
			end
			if equipA.level <=  heroLevel and  equipB.level > heroLevel then
				return true
			end
			if equipA.isSuit  == equipB.isSuit then
                -- 是否是套装 相同，则取坯子顺
				local aShowType = equipDataA.m_showType
				local bShowType = equipDataB.m_showType
				if aShowType ~= "no" then
					aShowType = "1"
				end
				if bShowType ~= "no" then
					bShowType = "1"
				end

				if  aShowType == bShowType then --true or
                    if equipA.level == equipB.level then
						local colorA = equipDataA.m_color
						local colorB = equipDataB.m_color
                        if colorA == colorB then
							return equipDataA.m_strengthLevel > equipDataB.m_strengthLevel
						else
							return colorA > colorB
						end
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
	    for i,v in ipairs(equipData) do
	    	local equipInfo = EquipmentController:call("getMyEquipInfoByUuid",tostring(v))
			equipInfo = tolua.cast(equipInfo,"MyEquipmentInfo")
			if not (equipInfo:call("getBeOn") == true and equipInfo:call("getHeroId") == self.m_heroId) then
				if tonumber(equipInfo:call("getUniversal")) ~= 1 then
					dataList[#dataList + 1] = v
				end
			end
			for i=1,#tt do
				dataList[#dataList + 1] = tt[i]
			end
	    end


	end
	if equipType == 7 then
		table.insert(dataList,"moreLongjing")
	else
	    table.insert(dataList,"moreEquip")
		table.insert(dataList,"moreSuit")
	end
	-- dump(dataList, " dataList is: ")
    self.m_tableView:reloadData()
end

function NewHeroEquipPanel:initTableView()
	if self.m_tableView ~= nil then
		self.m_tableView:removeFromParent()
	end
	self.m_tableView = cc.TableView:create(self:getContentSize())
	self:addChild(self.m_tableView)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(NewHeroEquipPanel.scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)
    self.m_tableView:registerScriptHandler(NewHeroEquipPanel.tableCellTouched,cc.TABLECELL_TOUCHED)
    self.m_tableView:registerScriptHandler(NewHeroEquipPanel.cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(NewHeroEquipPanel.tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(NewHeroEquipPanel.numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
end

function NewHeroEquipPanel.scrollViewDidScroll(view)

end

function NewHeroEquipPanel.tableCellTouched(tab,cell)
end

function NewHeroEquipPanel.cellSizeForTable(tab,idx)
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
			--retrofit
			local retrofitCtr = EquipRetrofitController:getInstance()
			local open = retrofitCtr:isOpenRetrofit()
			open = open and equipInfo:call('getRetrofit')
			if open then
				local num = retrofitCtr:getRetrofitModel():getRetrofitAttributesNum(equipInfo:call('getRetrofitAttrStr'), equipInfo:call('getEquipId'))
				height = height + 25 * num
			end
			return 640, height
		else
			return 640,240
		end
	end
end

function NewHeroEquipPanel.tableCellAtIndex(tab, idx)
	local cell = tab:dequeueCell()
	local topCell = idx==0
	if not cell then
		local equipCell = HeroEquipCell.new()
		cell = equipCell:create(dataList[idx+1],topCell, m_extendData)
	else
		cell:refresh(dataList[idx+1],topCell, m_extendData)
	end
	cell.m_heroId = cacheHeroId
	return cell
end

function NewHeroEquipPanel.numberOfCellsInTableView(tab)
  return table.getn(dataList)
end


function NewHeroEquipPanel:onTouchBegan(x, y)
	-- return true
end

function NewHeroEquipPanel:onTouchMoved(x, y)
end
function NewHeroEquipPanel:onTouchEnded( x, y )
end

return NewHeroEquipPanel







