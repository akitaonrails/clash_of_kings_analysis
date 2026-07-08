--战技书 出征 选择阵法 战技书
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local BattleBookCtl = require("game.BattleBook.BattleBookCtl").getInstance()
local BattleBookConst = require("game.BattleBook.BattleBookConst")
local BattleBookSelectView = class('BattleBookSelectView', function ( )
    return PopupBaseView:create()
end)


function BattleBookSelectView:create(bookUuid,dict,heroId)
    local view = BattleBookSelectView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "tactical_face")
	CCLoadSprite:call("loadDynamicResourceByName", "BattleBook_face")
    Drequire("game.BattleBook.BattleBookSelectView_ui"):create(view,0)
    if view:initView(bookUuid,dict,heroId) then
        return view
    end
end


function BattleBookSelectView:getIsCityDef(dict)

    if  dict then 
		local dictData = dictToLuaTable(dict)
		if dictData.type ~= nil then
			return dictData.type == "cityDefenseBook"
		end 
		
	end 
	return false
end 
function BattleBookSelectView:getTittleName(dict)
	
	if not dict  then 
		return "361015"
	end 
    
	local flag = self:getIsCityDef(dict)
	if  flag then 
		return "369995"
	end 

	return "9700220"
end 

function BattleBookSelectView:getIsOpenAllDeployed(dict)
	if dict then 
		local dictData = dictToLuaTable(dict)
		if dictData.isOpenAllDeployed ~= nil then
			return dictData.isOpenAllDeployed == "true"
		end 
	end 
	return false
end

function BattleBookSelectView:initView( bookUuid,dict,heroId )
	self:registerTouchFuncs()
	self.config = BattleBookCtl:getConfig()
	self.bookUuid = bookUuid or "" --选择的bookUid
	self.def_bookUuid = bookUuid or "" -- 默认的Uuid 
	self.marchDict = dict --是不是 出征界面选择 阵法或战技书  
	self.isCityDef  = self:getIsCityDef(dict)
	self.isOpenAllDeployed = self:getIsOpenAllDeployed(dict)
	local title = self:getTittleName(dict)
	self.ui.m_titleLabel:setString(getLang(title))
    self.ui.m_btnSwitch:setVisible(false )
	-- local BattleBookConst = require("game.BattleBook.BattleBookConst")
	
    -- if not self.marchDict then
	-- 	local attrSize = self.ui.m_tbAttr:getViewSize()
	--     local bookSize = self.ui.m_tbAttr:getViewSize()
	-- --	self.ui.m_tbAttr:setViewSize(cc.size(attrSize.width,attrSize.height+58))
	-- 	self.ui.m_tbAttr:setViewSize(cc.size(attrSize.width,attrSize.height))
	-- 	self.ui.m_tbAttr:setPositionY(self.ui.m_tbAttr:getPositionY())
	-- 	self.ui.m_tbBook:setViewSize(cc.size(bookSize.width,bookSize.height + 50))
	-- 	self.ui.m_line:setPositionY(self.ui.m_line:getPositionY())
 	self.heroId = heroId
	-- 	self:refreshBooks()
	-- 	return true
	-- end
	-- --self.ui.m_btnSwitch:setVisible(true )

	-- self.tag = self.bookUuid == "" and 1 or 2
	-- self:refreshMarchUI(self.tag)
	self:refreshBooks()
    return true
end
function BattleBookSelectView:refreshMarchUI(tag)
	if isFunOpenByKey('formation_train_close_1') then
		if tag == 1 then
			tag = 2
			self.tag = tag
		end
 		self.ui["m_pageBtn1"]:setVisible(false)
		self.ui["m_pageLine"]:setVisible(false)
		self.ui["m_pageBtn2"]:setPreferredSize(cc.size(580,58))
		self.ui["m_pageBtn2"]:setPositionX(-3)
	end
	for i=1,2 do
		self.ui["m_pageBtn"..i]:setEnabled(i~=tag)
	end
	self.ui.m_selectTbl:setVisible(tag == 1)
	self.ui.m_tbBook:setVisible(tag == 2)
	if tag == 1 then
		--阵法页
        self:refreshFTData()
	elseif tag == 2 then
		--技能书页
        self:refreshBooks()
	end
end
function BattleBookSelectView:refreshBooks()
	--分成四个一组
	if not self.bookData then

		local excludeId = nil
		if self.marchDict then
			local dictData = dictToLuaTable(self.marchDict)
			if dictData and dictData.excludeId then
				excludeId = dictData.excludeId
			end
		end

		local array = BattleBookCtl:getCreateBookUuid()
		local bookUuids = {}
		for i,v in ipairs(array) do
			if  not excludeId or excludeId ~= v then
				table.insert(bookUuids,v)
			end
		end

		self.bookData = {}
		local index

		local  onWearFrom =   (not self.marchDict)  and BattleBookConst.WEARTYPE_ORIGIN.HERO or   BattleBookConst.WEARTYPE_ORIGIN.MARCH

		if self.isCityDef  then 
			onWearFrom = BattleBookConst.WEARTYPE_ORIGIN.DEF_CITY

		end 
		--装备来源 1，英雄 2 出征 3 防御
		for i,v in ipairs(bookUuids) do
			index = math.floor((i-1)/4) +1
			if not self.bookData[index] then
				self.bookData[index] = {}
			end
			local isSelect = self.bookUuid == v
			-- unMarch  这里需要判断是不是从行军UI进入的战技书
		
			table.insert(self.bookData[index],{bookUuid = v,isSelect = isSelect,heroId = self.heroId
			    ,onWearFrom = onWearFrom,isOpenAllDeployed = self.isOpenAllDeployed})
			if isSelect then
				self.idx = index
				self.touchIdx = #self.bookData[index]
				
			end
		end
		
		
	end

	local miny = self.ui.m_tbBook:minContainerOffset().y
	 local pos = self.ui.m_tbBook:getContentOffset()

	self.ui:setTableViewDataSource("m_tbBook",self.bookData)

	local mincurry = self.ui.m_tbBook:minContainerOffset().y
	pos.y = pos.y - miny + mincurry
	self.ui.m_tbBook:setContentOffset(pos)

	self:refreshAttrData()
    
	if self.bookUuid == self.def_bookUuid  then 

		if  self.def_bookUuid == "" and self.bookUuid == "" then 
			self.ui.m_confirmBtn:setEnabled(true)
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn,  getLang("9461731"))
		else 
			self.ui.m_confirmBtn:setEnabled(false)
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn,  getLang("9461731"))
		end 
		
	else 
		self.ui.m_confirmBtn:setEnabled(true)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, self.bookUuid == "" and getLang("119003") or getLang("9461731"))
	end 

	--
	
end

function BattleBookSelectView:refreshAttrData()
	self.ui.m_propTip:setVisible( self.bookUuid == "")
	self.ui.m_tbAttr:setVisible( self.bookUuid ~= "")
	if  self.bookUuid == ""  then
		self.ui.m_propTip:setString(getLang("361015"))
	    return 
	end
	-- local BattleBookConst = require("game.BattleBook.BattleBookConst")
	local bookInfo = BattleBookCtl:getBookInfoByUuid(self.bookUuid )
	local effectIndex = bookInfo and bookInfo.effectIndex or "6"
	local data = {}
	local advanceEffect = {}
	local attData = {}
	local maxGeneration = self.config:getMaxGeneration()
	for generation = 1, maxGeneration do
		local baseConfigs = self.config:getBaseConfigsByArmy(generation,bookInfo.armyType)
		for i,v in ipairs(baseConfigs) do
			local level = bookInfo and bookInfo.levels[tonumber(v.index)] or 0
			local upConfig = self.config:getUpConfigByLv(v.id,level) 
			if v.skillType == BattleBookConst.SKILLTYPE.BASE then
				local effectDesc = self.config:getEffectConfig(upConfig)
				effectDesc.type = BattleBookConst.ATTRCELL.BOOK
				if  not attData[effectDesc.dialogId] then
					attData[effectDesc.dialogId] = effectDesc
				else
					local cellData = attData[effectDesc.dialogId]
					cellData.valueCfgNum = cellData.valueCfgNum + effectDesc.valueCfgNum
					cellData.value = DataController.LuaEffectController:getEffectFormatStr(cellData.effect,cellData.valueCfgNum)
				end
			else
				if effectIndex == v.index then -- 已激活
					local wearType = self.marchDict and  BattleBookConst.WEARTYPE.ZHENFA or BattleBookConst.WEARTYPE.HERO 
					local effectDesc = self.config:getEffectConfig(upConfig,wearType)
					effectDesc.type = BattleBookConst.ATTRCELL.BOOK
					advanceEffect = effectDesc
				end
			end
		end
	end
	
	for key, v in pairs(attData) do
		table.insert(data,v)
	end
	table.insert(data,advanceEffect)

	self.ui:setTableViewDataSource("m_tbAttr",data)
	
end
function BattleBookSelectView:onSelectBook(data)
	local touchIdx = data.touchIdx
	local idx = data.index
	if self.idx ~= idx or self.touchIdx ~= touchIdx then
		if self.bookData[self.idx] and self.bookData[self.idx][self.touchIdx] then
			self.bookData[self.idx][self.touchIdx].isSelect = false
		end
		if self.bookData[idx][touchIdx] then
			self.bookData[idx][touchIdx].isSelect = true
			self.bookUuid = self.bookData[idx][touchIdx].bookUuid
         end
	else
		if self.bookData[idx][touchIdx] then
			self.bookData[idx][touchIdx].isSelect = not self.bookData[idx][touchIdx].isSelect
			self.bookUuid = self.bookData[idx][touchIdx].isSelect and self.bookData[idx][touchIdx].bookUuid or ""
         end

	end


	self.idx = idx
	self.touchIdx = touchIdx

   self:refreshBooks()
end
function BattleBookSelectView:onClickPage(pSender, event)
	local tag = pSender:getTag()
	if tag == self.tag then
		return
	end
    self:refreshMarchUI(tag)
	self.tag = tag
end
--阵法界面-----------
function BattleBookSelectView:refreshFTData()
	if not self.marchDict then return end
	if not 	self.selectList then
		local openType = 0 -- 0:出征选择界面  1:编队MarchFormationView 2死斗 3忽略出征防守状态
		local dictData = dictToLuaTable(self.marchDict)
		if dictData.type ~= nil then
			if dictData.type == "MarchFormation" then
				openType = 1
			elseif dictData.type == "MarchDead" then    --领主死斗
				openType = 2
			elseif dictData.type == "Knight" then
				openType = 3
			end
		end
        local m_excludeIds =  dictData.excludeIds or {}
		self.control = FormationTrainCtr:getInstance()
		local m_type = tonumber(dictData.type) or 0 --1/选择守护阵法界面 0/出征选择
		self.selectID = tonumber(dictData.aormationId) or -1
		self.bagModel = self.control:getBagModel()
		self.selectList = self.bagModel:getBattleItems({type = m_type, openType = openType, excludeIds = m_excludeIds})
		local obj = self:getPageDataByPage(self.selectID)
		if obj then
			obj.select = true
		else
			self.selectID = -1
		end
		self.ftPages = self.bagModel:getFTPages()
	end
	self.ui:setTableViewDataSource("m_selectTbl",self.selectList)
    self:refreshPros()
end
function BattleBookSelectView:getPageDataByPage( page )
	-- 根据阵法页获取阵法信息
	if page == -1 then
		return null
	end
	local idx1 = math.floor((page-1)/4)+1
	local idx2 = (page-1)%4+1
	if self.selectList[idx1] and self.selectList[idx1][idx2] then
		return self.selectList[idx1][idx2]
	end
end

function BattleBookSelectView:getPagePros( page )
	-- 获取阵法页的属性
	if not self._pageTems then
		self._pageTems = {}
	end
	local data = self._pageTems[page]
	if not data  then
		data = self.bagModel:getPageEffects(self.ftPages[page] or {})
        for i,v in ipairs(data) do
			v.dialog = getLang(v.effectConfig.dialog)
			v.value = self.control:getValueByValueType(v.total, v.effectConfig.valuetype)
		end
		self._pageTems[page] = data
	end
	return data
end

function BattleBookSelectView:refreshPros(  )
	self.ui.m_propTip:setString(getLang("9700219"))
	-- 刷新属性
	self.ui.m_tbAttr:setVisible(self.selectID ~= -1)
	self.ui.m_propTip:setVisible(self.selectID == -1)
	if self.selectID ~= -1 then
		local prosList = self:getPagePros(self.selectID)
		self.ui:setTableViewDataSource("m_tbAttr",prosList)
	end
end

function BattleBookSelectView:onSelectItem( page )
	-- 选中阵法
	if page == self.selectID then
		local obj = self:getPageDataByPage(page)
	   	if obj then
	   		obj.select = not obj.select
	   	end
	   	self.selectID = -1
	else
		local obj = self:getPageDataByPage(self.selectID)
	   	if obj then
	   		obj.select = false
	   	end
	   	obj = self:getPageDataByPage(page)
	   	if obj then
	   		obj.select = true
	   	end
	   	self.selectID = page
	end
	self.ui:setTableViewDataSource("m_selectTbl",self.selectList)

	self:refreshPros()
end
--其他----------------------------------------------

function BattleBookSelectView:onTouchBegan( x,y )
    self.touchType = 0
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.touchType = 1
    end
    return true
end

function BattleBookSelectView:onTouchMoved(x,y)
    
end

function BattleBookSelectView:onTouchEnded( x,y )
    if not isTouchInside(self.ui.m_touchLayer,x,y) and self.touchType ~= 1 then
		self:onClickBack()
    end
end

function BattleBookSelectView:onClickBack(  )
    self:call("closeSelf")
end


function BattleBookSelectView:checkBookState(bookUuid)

      local bookInfo = BattleBookCtl:getBookInfoByUuid(bookUuid)
       
      if bookInfo.onType == BattleBookConst.WEARTYPE.NOT then
          return  false 
      end 
 
      if  bookInfo.onType == BattleBookConst.WEARTYPE.HERO then 
          return true 
	  elseif bookInfo.onType == BattleBookConst.WEARTYPE.ZHENFA then 
           return   bookInfo.state == "1"   or   bookInfo.state == "2"
      else 
		   return false
      end 
end 

function BattleBookSelectView:onClickConfirm( ... )
	if self.tag == 1 then
	    --选择的是阵法
		if self.selectID == -1 then
			self.selectID = ''
		else
			self.selectID = tostring(self.selectID)
		end
		CCSafeNotificationCenter:postNotification("msg_battleview_aormation",CCString:create(self.selectID))
	else
          if  self.def_bookUuid == "" and self.bookUuid == "" then 
			 self:onClickBack()
			 return 
		  end 
		local  callback = function()
				if self.isCityDef then 
					--local operType = (self.bookUuid ~= ""  and  self.bookUuid ~= BattleBookCtl:getGuardBookUuid())  and  2 or 1
					BattleBookCtl:reqOperateGuard(self.bookUuid, 1)
				else 
					CCSafeNotificationCenter:postNotification("msg_battleview_bookUuid",CCString:create(self.bookUuid))
				end 
					self:onClickBack()
		 end 

		 if self.bookUuid == "" then 
			local confirmFunc = function()
				if self.isCityDef then 
					--local operType = (self.bookUuid ~= ""  and  self.bookUuid ~= BattleBookCtl:getGuardBookUuid())  and  2 or 1
					BattleBookCtl:reqOperateGuard(BattleBookCtl:getGuardBookUuid(), 2)
				else 
					CCSafeNotificationCenter:postNotification("msg_battleview_bookUuid",CCString:create(self.bookUuid ))
				end 
				self:onClickBack()
			end  
			YesNoDialog:show(getLang("53109850"), confirmFunc)
		 elseif not self:checkBookState(self.bookUuid) or self.isOpenAllDeployed then 
		    callback()
		 else 
			
			local  tagType =   (not self.marchDict)  and BattleBookConst.WEARTYPE_ORIGIN.HERO or   BattleBookConst.WEARTYPE_ORIGIN.MARCH

		    if self.isCityDef then 
				tagType = BattleBookConst.WEARTYPE_ORIGIN.DEF_CITY
			end 
			local params = {}
			params = {
				defUuid = self.def_bookUuid,
				tagUuid = self.bookUuid,
				tagType = tagType,
                heroId = self.heroId,
			}
		 	local view =  Drequire("game.BattleBook.BattleBookSelectConfirm"):create(params,callback)
		  	PopupViewController:addPopupView(view)
		 end 
		

		--选择的是战技书
		
	
	end
	-- self:onClickBack()
end
function BattleBookSelectView:onEnter( ... )
	-- body
	gNotifierCenter:listen(Events.FTBattleItemSelect, self.onSelectItem, self)
	BattleBookCtl:getEvent('msg_BattleBook_select'):add(self.onSelectBook,self)
end


function BattleBookSelectView:onExit( ... )
	-- body
	gNotifierCenter:ignore(Events.FTBattleItemSelect, self.onSelectItem, self)
	BattleBookCtl:getEvent('msg_BattleBook_select'):remove(self.onSelectBook,self)
end

return BattleBookSelectView