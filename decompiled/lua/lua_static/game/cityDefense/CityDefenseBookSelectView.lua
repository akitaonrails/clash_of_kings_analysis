--[[********************************************************************************************
 ***                                      COK - 守城阵法                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                         守城阵法 界面                                         *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local BattleBookCtl = require("game.BattleBook.BattleBookCtl").getInstance()
local BattleBookConst = require("game.BattleBook.BattleBookConst")

local CityDefenseBookSelectView = class('CityDefenseBookSelectView', function ( )
    return PopupBaseView:create()
end)

 --[[********************************************************************************************
 * create -- 创建                                                                               *
 *                                                                                             *
 *=============================================================================================]]
function CityDefenseBookSelectView:create()
    local view = CityDefenseBookSelectView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "tactical_face")
    Drequire("game.cityDefense.CityDefenseBookSelectView_ui"):create(view,0)
    if view:initView() then
        return view
    end
end

 --[[********************************************************************************************
 * initView -- 初始化视图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function CityDefenseBookSelectView:initView()
	self:registerTouchFuncs()
	self.config = BattleBookCtl:getConfig()
	self.bookUuid = "" --选择的bookUid
	local title = "369995" --369995=守城阵法设置
	self.ui.m_titleLabel:setString(getLang(title))
	self.ui.m_btnSwitch:setVisible( true )
	self.tag = self:findDeffense()
	self:refreshMarchUI(self.tag)
    return true
end

 --[[********************************************************************************************
 * findDeffense -- 查找守城的类别                                                                *
 *                 如果当前守城设置为战技书，则返回2，否则范围1                                       *
 *                                                                                             *
 *=============================================================================================]]
function CityDefenseBookSelectView:findDeffense()
    local bookUuids = BattleBookCtl:getCreateBookUuid()
    for i,v in ipairs(bookUuids) do
        local bookInfo = BattleBookCtl:getBookInfoByUuid( v )
        if bookInfo.state == "1" then
            return 2
        end
    end
    return 1    
end

 --[[********************************************************************************************
 * refreshMarchUI -- 刷新阵法与战技书切换按钮                                                      *
 *                                                                                             *
 *=============================================================================================]]
function CityDefenseBookSelectView:refreshMarchUI(tag)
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

 --[[********************************************************************************************
 * refreshBooks -- 刷新战技书                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function CityDefenseBookSelectView:refreshBooks()
	--分成四个一组
	if not self.bookData then
		local bookUuids = BattleBookCtl:getCreateBookUuid()

		self.bookData = {}
		local index
		for i,v in ipairs(bookUuids) do
			index = math.floor((i-1)/4) +1
			if not self.bookData[index] then
				self.bookData[index] = {}
			end
			local isSelect = self.bookUuid == v

            if not isSelect then 
                local bookInfo = BattleBookCtl:getBookInfoByUuid( v )
                if bookInfo.state == "1" then
                    isSelect = true
                    self.bookUuid = v
                end
            end

			table.insert(self.bookData[index],{bookUuid = v,isSelect = isSelect,heroId = self.heroId})
			if isSelect then
				self.idx = index
				self.touchIdx = #self.bookData[index]
				
			end
			
		end
		
		
	end
	self.ui:setTableViewDataSource("m_tbBook",self.bookData)
	self:refreshAttrData()
end

--[[********************************************************************************************
* refreshAttrData -- 刷新属性详情                                                               *
*                                                                                             *
*=============================================================================================]]
function CityDefenseBookSelectView:refreshAttrData()
	self.ui.m_propTip:setVisible( self.bookUuid == "")
	self.ui.m_tbAttr:setVisible( self.bookUuid ~= "")
	if  self.bookUuid == ""  then
		self.ui.m_propTip:setString(getLang("361015"))
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("369997")) --369996=卸下 --369997=驻守
	    return 
    else
        self.bookInfo = BattleBookCtl:getBookInfoByUuid( self.bookUuid )
        local state = self.bookInfo.state
        if state == "1" then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("369996")) --369996=卸下 --369997=驻守
        else
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("369997")) --369996=卸下 --369997=驻守
        end
	end
	local BattleBookConst = require("game.BattleBook.BattleBookConst")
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
					local wearType = BattleBookConst.WEARTYPE.ZHENFA
					local effectDesc = self.config:getEffectConfig(upConfig, wearType)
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

--[[********************************************************************************************
* onSelectBook -- 选择战技书                                                                    *
*                                                                                             *
*=============================================================================================]]
function CityDefenseBookSelectView:onSelectBook(data)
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

--[[********************************************************************************************
* onClickPage -- 切换阵法与战技书                                                                *
*                                                                                             *
*=============================================================================================]]
function CityDefenseBookSelectView:onClickPage(pSender, event)
	local tag = pSender:getTag()
	if tag == self.tag then
		return
	end
    self:refreshMarchUI(tag)
	self.tag = tag
end

--[[********************************************************************************************
* refreshFTData -- 阵法界面                                                                     *
*                                                                                             *
*=============================================================================================]]
function CityDefenseBookSelectView:refreshFTData()
	if not 	self.selectList then
		local openType = 4
        local m_excludeIds = {}
		self.control = FormationTrainCtr:getInstance()
		local m_type = 1 --1/选择守护阵法界面 0/出征选择
		self.selectID = -1 
		self.bagModel = self.control:getBagModel()
		self.selectList = self.bagModel:getBattleItems({type = m_type, openType = openType, excludeIds = m_excludeIds})
		local obj = self:getPageDataByPage(self.selectID)
		if obj then
			obj.select = true
		else
            for i, v in ipairs(self.selectList[1]) do
                local pageInfo = self.bagModel:getPageByIdx(v.page)
                if tonumber(pageInfo.defence) == 1 then
                    self.selectID = v.page
                    v.select = true
                end
            end
		end
		self.ftPages = self.bagModel:getFTPages()
	end
	self.ui:setTableViewDataSource("m_selectTbl",self.selectList)
    self:refreshPros()
end

--[[********************************************************************************************
* getPageDataByPage -- 根据阵法页获取阵法信息                                                     *
*                                                                                             *
*=============================================================================================]]
function CityDefenseBookSelectView:getPageDataByPage( page )
	-- 根据阵法页获取阵法信息
	if page == -1 or page == "" then
		return null
	end
	local idx1 = math.floor((page-1)/4)+1
	local idx2 = (page-1)%4+1
	if self.selectList[idx1] and self.selectList[idx1][idx2] then
		return self.selectList[idx1][idx2]
	end
end

--[[********************************************************************************************
* getPagePros -- 获取阵法页的属性                                                                *
*                                                                                             *
*=============================================================================================]]
function CityDefenseBookSelectView:getPagePros( page )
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

--[[********************************************************************************************
* refreshPros --                                                                              *
*                                                                                             *
*=============================================================================================]]
function CityDefenseBookSelectView:refreshPros(  )
	self.ui.m_propTip:setString(getLang("9700219"))
	-- 刷新属性
	self.ui.m_tbAttr:setVisible(self.selectID ~= -1)
	self.ui.m_propTip:setVisible(self.selectID == -1)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("369997")) --369996=卸下 --369997=驻守

    if self.selectID ~= -1 then 
        local pageInfo = self.bagModel:getPageByIdx(self.selectID)
	    local pageDefence = tonumber(pageInfo.defence)
        if pageDefence == 1 then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("369996")) --369996=卸下 --369997=驻守
        else
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("369997")) --369996=卸下 --369997=驻守
        end
    end

	if self.selectID ~= -1 then
		local prosList = self:getPagePros(self.selectID)
		self.ui:setTableViewDataSource("m_tbAttr",prosList)
	end

end

--[[********************************************************************************************
* onSelectItem --                                                                              *
*                                                                                             *
*=============================================================================================]]
function CityDefenseBookSelectView:onSelectItem( page )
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

function CityDefenseBookSelectView:onTouchBegan( x,y )
    self.touchType = 0
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.touchType = 1
    end
    return true
end

function CityDefenseBookSelectView:onTouchMoved(x,y)
    
end

function CityDefenseBookSelectView:onTouchEnded( x,y )
    if not isTouchInside(self.ui.m_touchLayer,x,y) and self.touchType ~= 1 then
		self:onClickBack()
    end
end

function CityDefenseBookSelectView:onClickBack(  )
    self:call("closeSelf")
end

--[[********************************************************************************************
* onClickConfirm -- 设置守城按钮点击                                                             *
*                                                                                             *
*=============================================================================================]]
function CityDefenseBookSelectView:onClickConfirm( ... )
	if self.tag == 1 then
	    --选择的是阵法
		if self.selectID == -1 then
			self.selectID = ''
		else
			self.selectID = tostring(self.selectID)
		end

        if self.selectID == "" then
            return
        end
		
        --9700222=是否将此阵法设置为守城阵法
	    --9700223=是否取消此阵法为守城阵法
	    local pageInfo = self.bagModel:getPageByIdx(self.selectID)

		if pageInfo == nil then 
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("369991")) --369991=没有选择任何守城阵法
			return
		end

	    local pageDefence = tonumber(pageInfo.defence)
	    local dialog = getLang('9700222')
	    local putOn = true
	    if pageDefence == 1 then
	    	putOn = false
	    	dialog = getLang('9700223')
	    end
		local selectID = self.selectID
	    local dialogView = YesNoDialog:call("showYesDialog", dialog,false,cc.CallFunc:create(function() 
	    	local cmdManager = FormationTrainCtr:getInstance():getCmdManager()
	    	cmdManager:reqFormationTrainDefence(selectID, putOn)
	    end ), false)
	else
		--选择的是战技书
        self.bookInfo = BattleBookCtl:getBookInfoByUuid( self.bookUuid )

		if self.bookInfo == nil then 
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("369992")) --369992=没有选择任何守城战技书
			return
		end

        local state = self.bookInfo.state
	    local dialog = getLang('361084') -- 默认空闲 --是否将此阵法设置为守城阵法
		local bookUuid = self.bookUuid
	    local operType = 1 
	    if self.bookInfo.onType == BattleBookConst.WEARTYPE.HERO then
	    	YesNoDialog:show(getLang('361080')) -- 已穿请卸
	    	return
	    elseif self.bookInfo.onType == BattleBookConst.WEARTYPE.ZHENFA then
	    	if state == "0" then 
	    		local guardUuid = BattleBookCtl:getGuardBookUuid()
	    		if not string.isNilOrEmpty(guardUuid) then
	    			dialog = getLang('361082') --设置将替换原有
	    		end
	    	elseif state == "1" then -- 守城中
	    		operType = 2
	    		dialog = getLang('361085') --是否取消此阵法为守城阵法
	    	elseif state == "2" then -- 出征中
	    		YesNoDialog:show(getLang('361081'))
	    		return
	    	end
	    end

	    local function confirmFunc()
	    	BattleBookCtl:reqOperateGuard(bookUuid, operType) 
	    end
	    YesNoDialog:show(dialog, confirmFunc)
	end
	self:onClickBack()
end

function CityDefenseBookSelectView:onClickCancel(  )
    self:onClickBack()
end

function CityDefenseBookSelectView:onEnter( ... )
	-- body
	gNotifierCenter:listen(Events.FTBattleItemSelect, self.onSelectItem, self)
	BattleBookCtl:getEvent('msg_BattleBook_select'):add(self.onSelectBook,self)
end


function CityDefenseBookSelectView:onExit( ... )
	-- body
	gNotifierCenter:ignore(Events.FTBattleItemSelect, self.onSelectItem, self)
	BattleBookCtl:getEvent('msg_BattleBook_select'):remove(self.onSelectBook,self)
end

return CityDefenseBookSelectView