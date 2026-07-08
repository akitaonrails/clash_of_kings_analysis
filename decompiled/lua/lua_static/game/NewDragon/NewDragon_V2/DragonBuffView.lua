local DragonBuffView = class("DragonBuffView",function ( )
	return cc.Layer:create()
end)

DragonBuffView.__index = DragonBuffView
local dragonXmlData = CCCommonUtilsForLua:getGroupByKey("dragonDetails")

local DragonColor={
    [1]="BG_zhuangbeikuang_bai.png",
    [2]="BG_zhuangbeikuang_lv.png",
    [3]="BG_zhuangbeikuang_lan.png",
    [4]="BG_zhuangbeikuang_zi.png",
    [5]="BG_zhuangbeikuang_cheng.png",
    [6]="BG_zhuangbeikuang_jin.png",
}

function DragonBuffView:create(uuid,viewSize)
	local view = DragonBuffView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "Equipment2025_face")
	self.actCtl = require("game.NewDragon.NewDragon_V2.DragonSkillSuitControler").getInstance()
	Drequire("game.NewDragon.NewDragon_V2.DragonBuffView_ui"):create(view,0,viewSize)
	if view:initView(uuid) then
		return view
	else
		return nil
	end	
end

function DragonBuffView:initView(uuid)
	self.m_uuid = uuid
	self.CELL_NUM = 3
	self.CELL_H = 53
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

	local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo then                
        local name = dragonInfo:call("getName")
        local level = dragonInfo:call("getLevel")
		local state = dragonInfo:call("getState")
		local power = CC_CMDITOA(dragonInfo:call("getPower"))
		local NickName = dragonInfo:call("getNickName")
		local headPic = dragonInfo:call("getHeadPic")
		local flag = dragonInfo:call("getUseFlag")
		self.dragonId = dragonInfo:call("getBaseId")
		if NickName == "" then
			self.ui.m_nameTxt:setString(getLang(name))
		else
			self.ui.m_nameTxt:setString(NickName)
		end
		if PowerCtrl:getInstance():isOpenDragonPower() then
        	local power = DragonController:getSingleDragonPower(dragonInfo)
			self.ui.m_powerTxt:setString(CC_CMDITOA(power))
		else
        	self.ui.m_powerTxt:setString(tostring(power))
		end
        self.ui.m_levelTxt:setString("Lv."..tostring(level))

        local spritePic = CCLoadSprite:call("createSprite", headPic)
        -- spritePic:setPosition(0,80)
        self.ui.m_head:addChild(spritePic)

        --切换底色
	    local color = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", dragonInfo:call("getBaseId"), "color"))
	    local sprBG = DragonColor[color+1]
	    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprBG)
	    if sf then
	        self.ui.m_colorBg:setSpriteFrame(sf)
	    end
        
		if flag == 1 then
			self.ui.m_stateTxt:setString(getLang("115333")) --驻守
		else
			self.ui.m_stateTxt:setString(getLang("153591")) --空闲			
		end
		itemId = dragonInfo:call("getItemId")
		--攻击力
		local temp = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", itemId, "attack"))
		temp = (temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhancePlus)) + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhance)
		self.ui.m_AttackLabel:setString(string.format("%s: %s", getLang("9200433"), CC_CMDITOA(temp)))	--9200433=攻击力

		--暴击几率
		temp = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", itemId, "crit_rate"))
		temp = temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritRateEnhance)
		self.ui.m_DoubleLabel:setString(string.format("%s: %s%%", getLang("4200056"), CC_CMDITOA(temp)))--4200056=龙暴击几率
		
		--暴击伤害
		temp = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", itemId, "crit_damage"))
		temp = temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritDamageEnhance)
		self.ui.m_ValueLabel:setString(string.format("%s: %s%%", getLang("4200057"), CC_CMDITOA(temp)))	--4200057=龙暴击伤害

		-- 当前龙是否允许进阶
		self.ui.m_gradeSpr:setVisible(false)
        if DragonConfig:isUpgradeOpen(dragonInfo:call("getBaseId"), level) then
            local dragonStage = dragonInfo:call("getGrade")             --当前阶
            local dragonMaxGrade = dragonInfo:call("getMaxGrade")       --当前最大阶
            Dprint('DragonListCell_New:refreshCell grade',dragonStage, dragonMaxGrade)
            if dragonStage < dragonMaxGrade then
                self.ui.m_gradeLabel:setString(getLang("4200152"))	--4200152=未升阶
            end
            if dragonStage > 0 then
                self.ui.m_gradeSpr:setVisible(true)
                self.ui.m_gradeLabel:setString(getLang("4200151"))	--4200151=已升阶
            end
        else
        	-- self.ui.m_levelTxt:setPositionY(0)
		end
		--需求更改：客户端自己计算属性作用，罗列出技能和天赋的加成描述
        -- local function callBack(param)
        -- 	self:refreshView(param)
        -- end
        -- local cmd = DragonBuffInfoCommand.create(self.m_uuid,callBack)
		-- cmd:send()
		DragonActiveSkillManagerNew.getInstance():reqDataAI(self.m_uuid)
		self:getBuffData()
		self:setGreenHide()
        return true
    else
        return false
    end
end

function DragonBuffView:setGreenHide()
    
    if isFunOpenByKey("onNostalgicDragon") then 
		self.ui.m_AttackLabel:setVisible(false)
		self.ui.m_DoubleLabel:setVisible(false)
		self.ui.m_ValueLabel:setVisible(false)
    end 
end 
--技能、天赋
function DragonBuffView:getBuffData()
	local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
	local skillArr = {}
	if dragonInfo then
		--技能
		if  nil == self.skillData then
			self.skillData = {}
			local level = dragonInfo:call("getLevel")
			local dragonSkill = dragonInfo:call("getSkill")
			local skillTable = string.split(dragonSkill, "|")					
			for i=1,#skillTable do
                if dragonInfo:call("checkSkillEndTime", skillTable[i]) then
					table.insert(skillArr, skillTable[i])
                    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", skillTable[i])
                    if skillInfo ~= nil then
                        local index = skillInfo:call("getIndex")
                        local unlockLevel = DragonController:call("getDragonSkillUnlockLevel",self.m_uuid,index)
                        local type = skillInfo:call("getType")--技能类型 1为被动技能 属性加成 2为战斗技能 出战有效(不显示)
                        if level >= unlockLevel and type ~= 2 then
                            local skillId = skillInfo:call("getItemId")
                            local skillLevel = skillInfo:call("getLevel")
                            local descDialog = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "desc")
                            local descNum = DragonController:getDragonSkillDescValue(skillId, skillLevel, true, true)
							local text = getLang(descDialog)--DragonController:getDragonSkillDesc(getLang(descDialog), descNum, skillId)
							local buffTbl = DragonActiveSkillManager.getInstance():processStrenBuff(skillId) or {}
							local val = descNum
							if #buffTbl ~= 0 then
								local strenLevel = skillInfo:call("getStrenLevel")
								local currentBuff = buffTbl[strenLevel]   
								for k,v in pairs(currentBuff or {}) do
									if k == descDialog then
										local showPer = string.find(descNum,"%%") and "%" or ""
										local tmp_descNum = string.gsub(descNum,"%%","")
										v = string.gsub(v,"%%","")
										local value = atoi(tmp_descNum) +atoi(v)
										--text = DragonController:getDragonSkillDesc(getLang(descDialog), tostring(value)..showPer, skillId)
										text=getLang(descDialog)
										val=tostring(value)..showPer
									end
								end	
							end

                            self.skillData[#self.skillData + 1] = {type=1,area=1,des=text,value=val}
                        end
                    end
                end
			end
			-- if #self.skillData > 0 then
			-- 	self.skillData[#self.skillData + 1] = {type=0,area=1,des=getLang("164820")}	--164820=技能
			-- end
		end

		--天赋
		local talantIds = DragonActiveSkillManagerNew.getInstance():getTalentIds(self.dragonId)
		if talantIds ~= nil and nil == self.taltanData then
			self.taltanData ={}
			local descTbl = {}
			for k,v in pairs(talantIds) do
				local curLv = DragonActiveSkillManagerNew.getInstance():getTalentCurLevel(self.dragonId,v)
				local type = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", v, "type"))
				if atoi(curLv) > 0 and type == 21 then					
					local talentInfo = DragonActiveSkillManagerNew.getInstance():getTalantDescAndEffect(self.dragonId,v)
					--根据文本号id作为key
					for k, v in ipairs(talentInfo) do
						local desc = v.desc
						local _percent = v.percent
						local _effect = atoi(v.effect)
						if descTbl[desc] == nil or descTbl[desc] == {} then
							descTbl[desc] = {effect=_effect,percent = _percent}
						else
							descTbl[desc] = {effect = descTbl[desc].effect + _effect,percent = _percent}
						end	
					end		
				end
			end
			for k,v in pairs(descTbl) do
				local value1
				if v.percent == 1 then
					value1 = string.format("%d%%", v.effect)
				else
					value1 = v.effect
				end
				local text = getLang(k)
				self.taltanData[#self.taltanData+1] = {type=1,area=2,des=text,value=value1}
			end
			-- if #self.taltanData > 0 then
			-- 	self.taltanData[#self.taltanData+1] = {type=0,area=2,des=getLang('4200148')}	--4200148=天赋
			-- end
		end
	end
	
	--套装数据
	self:updateSuitData(skillArr)
	
	self.checkNodes = {}
	self.posInfo = {}
	self.group = {}
	self.groupName = {}
	if self.skillData ~= nil and #self.skillData > 0 then
		table.insert(self.group, self.skillData)
		table.insert(self.groupName, "164820")
	end

	if self.arrSuitEffect ~= nil and #self.arrSuitEffect > 0 then
		table.insert(self.group, self.arrSuitEffect)
		table.insert(self.groupName, "190000")
	end

	if self.taltanData ~= nil and #self.taltanData > 0 then
		table.insert(self.group, self.taltanData)
		table.insert(self.groupName, "4200148")
	end

	for i, v in ipairs(self.group) do
		table.insert(self.checkNodes, self.ui["m_arrow"..i])
		self.posInfo[i]=
		{
			titleH=self.CELL_H, --标题高度
			allH=self.CELL_H, --展开后总高度
			state=1, --1.展开 0.收起
			name=self.groupName[i] --组名ID
		}

		local height = self:setEffect(i, v)
		self.posInfo[i].allH = height
	end
	
	self:setScrollView()
	-- local tableData = {}
	-- for k,v in pairs(self.skillData or {}) do
	-- 	tableData[#tableData+1] = v
	-- end

	-- for k,v in pairs(self.taltanData or {}) do
	-- 	tableData[#tableData+1] = v
	-- end
	local function sortData(a,b)
		if a.area ~= b.area then
			return a.area > b.area
		else
			return a.type > b.type
		end
	end
	if self.skillData ~= nil then
		table.sort(self.skillData,sortData)
	end

	if self.taltanData ~= nil then
		table.sort(self.taltanData,sortData)
	end
	-- self.ui:setTableViewDataSource("m_tableInfo",tableData)
	--self:setTableView(tableData)
end

function DragonBuffView:setEffect(idx, data)
	local cellHeight = 0
	local txtHeight = 40
	if #data > 0 then
		cellHeight = self.CELL_H + #data*txtHeight + 10
		self.ui["m_nodeBuff"..idx]:setVisible(true)
		self.ui["m_spr9Bg"..idx]:setPreferredSize(cc.size(600, cellHeight))
		self.ui["m_lblTitle"..idx]:setString(getLang(self.groupName[idx]))

		for i, v in ipairs(data) do
			local cell = Drequire("game.NewDragon.NewDragon_V2.DragonBuffCellNew"):create()
			cell:setAnchorPoint(ccp(0, 1))
			cell:setPosition(ccp(0, self.ui["m_nodeBuffList"..idx]:getContentSize().height - i*txtHeight))
			cell:refreshData(v)
			self.ui["m_nodeBuffList"..idx]:addChild(cell)
		end
	else
		self.ui["m_nodeBuff"..idx]:setVisible(false)
	end
	return cellHeight
end

--顶部套装列表
function DragonBuffView:updateSuitData(arrSkillId)
	local arrSuitId = {}
	for i, v in ipairs(arrSkillId) do
		local skillId = ""
		local skillInfo = DragonController:call("getDragonSkillInfoByUuid", v)
		if skillInfo then
			skillId = skillInfo:call("getItemId")
		end

		local needAdd = true
		local SPECIAL_INDEX = 7
		local skillIndex = skillInfo and skillInfo:call("getIndex") or 0
		if skillIndex == SPECIAL_INDEX then --特殊技能，需要花钱激活CD的
			local dragonInfo = DragonController:call("getDragonInfoByUuid",self.m_uuid)
			local leftTime = dragonInfo and (dragonInfo:call("getSkill8EndTime") - getTimeStamp()) or 0
			if leftTime <= 0 then --激活中
				needAdd = false
			end
		end

		if needAdd == true then
			--技能套装ID
			local dragonSkillSuitId = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "dragon_skill_suit_id")
			--Dprint(dragonSkillSuitId)
			if dragonSkillSuitId ~= nil and dragonSkillSuitId ~= "" then
				local isFind = false
				for j, v1 in ipairs(arrSuitId) do
					if arrSuitId[j].suitId == dragonSkillSuitId then --如果已经存在穿戴的相同套装，则num + 1
						arrSuitId[j].suitNum = arrSuitId[j].suitNum + 1
						isFind = true
						break
					end
				end

				--没有找到则加到数组中
				if not isFind then
					table.insert(arrSuitId, {
						suitId = dragonSkillSuitId,
						suitNum = 1
					})
				end
			end
		end
	end
	
	self.arrSuitEffect = {}
	for i, v in ipairs(arrSuitId) do
		local arrCfgs = self.actCtl:getSuitDataById(v.suitId)
		for i1, v1 in ipairs(arrCfgs) do
			if tonumber(v1.activited_num) <= tonumber(v.suitNum) then
				local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(v1.effect))
				local value1 = DataController.LuaEffectController:getEffectFormatStr(v1.effect, v1.effect_value)
				v1.des=desc
				v1.value = value1
				table.insert(self.arrSuitEffect, v1)
			end
		end
	end
end

--先解析表数据
function DragonBuffView:initTableData( )
	--属性数据
	self.totalData={}
	--标题数据
	self.titleData={}
	--以value为key,减少n次遍历
	for k,v in pairs(dragonXmlData or {}) do
		local effectTbl = string.split(v.effect,"|")
		if #effectTbl == 1 and tonumber(v.type) == 0 then
			self.titleData[#self.titleData+1]={name=v.name,area = tonumber(v.area),type=tonumber(v.type)}
		else
			local value = effectTbl[2]
			if value ~= nil then
				--洗牌
				self.totalData[tostring(value)]={buffId=v.id,effect=value,name=v.name,buff=v.buff,type=tonumber(v.type),area = tonumber(v.area),buff=tonumber(v.buff)}
			end
		end
	end
end

function DragonBuffView:refreshView(param)
	if param == nil then
		self.ui.m_tipLabel:setString(getLang("104925",getLang("104953")))	--104925=没有可被提升的{0}	104953=增益
		return
	end
	-- self:initTableData()

	--表数据
	self.tableData={}
	--根据area进行分组，type排序
	local tempTable={}
	for k,v in pairs(param or {}) do
		local buffValue = v
		local buffName = self.totalData[tostring(k)].name
		local buffArea = self.totalData[tostring(k)].area
		local buffType = self.totalData[tostring(k)].type
		local _buff = self.totalData[tostring(k)].buff
		-- 一条cell的数据
		local tmp={name=buffName,value=buffValue,area=buffArea,type=buffType,buff=_buff}
		table.insert(tempTable,tmp)	
	end
	local function sortByAreaAndType(a,b)
		if a.area == b.area then
			return a.type < b.type
		else
			return a.area < b.area
		end
	end
	table.sort(tempTable, sortByAreaAndType)

	local now_area = nil
	for k, v in pairs(tempTable or {}) do
		local area = v.area
		--加标题
		if now_area == nil or now_area ~= area then
			now_area = area
			local index = nil
			for _k ,_v in pairs(self.titleData or {}) do
				if now_area == _v.area then
					index = _k
				end
			end
			--成功找到标题
			if index ~= nil then
				table.insert(self.tableData,self.titleData[index])
			end
			table.insert(self.tableData,v)
		--加数据			
		else
			table.insert(self.tableData,v)
		end
	end
	if #self.tableData > 0 then
		--self.ui:setTableViewDataSource("m_tableInfo",self.tableData)
	else
		self.ui.m_tipLabel:setString(getLang("104925",getLang("104953")))	--104925=没有可被提升的{0}	104953=增益
	end
end

function DragonBuffView:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false

    for i,v in ipairs(self.checkNodes) do
        if isTouchInsideVis(v, x, y) then
            return true
        end
    end
end

function DragonBuffView:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function DragonBuffView:onTouchEnded(x, y)
    if self.touchMoved then
        return 
    end

	for i,v in ipairs(self.checkNodes) do
        if isTouchInsideVis(v, x, y) then
			if self.ui["m_spr9Bg"..i]:isVisible() then
				self.ui["m_spr9Bg"..i]:setVisible(false)
				self.ui["m_nodeBuffList"..i]:setVisible(false)
				self.ui["m_arrow"..i]:setRotation(-90)
				self.posInfo[i].state = 0
			else
				self.ui["m_spr9Bg"..i]:setVisible(true)
				self.ui["m_nodeBuffList"..i]:setVisible(true)
				self.ui["m_arrow"..i]:setRotation(90)
				self.posInfo[i].state = 1
			end
			break
        end
    end
	self:updateGroupPosition()
end

function DragonBuffView:setTableView(data)
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_infoList:getContentSize()
    scrollView:setViewSize(viewSize)
	scrollView:setPosition(cc.p(0,0))
	scrollView:setAnchorPoint(ccp(0,1))
    scrollView:setScale(1.0)
    -- scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
	self.ui.m_infoList:addChild(scrollView)
	
	local function createTitle(text)
		local node = cc.Node:create()
		local sprBG = CCLoadSprite:call("createScale9Sprite", "BG_danse04.png")
		sprBG:setAnchorPoint(ccp(0,1))
		sprBG:setPreferredSize(cc.size(640,34))
		-- sprBG:setPositionX(40)
		node:addChild(sprBG)

		local spr_left = CCLoadSprite:call("createSprite","DEC_zhuangshihuawen01.png")
		spr_left:setAnchorPoint(ccp(0.5,0.5))
		spr_left:setPosition(ccp(160,-18))
		node:addChild(spr_left)

		local spr_right = CCLoadSprite:call("createSprite","DEC_zhuangshihuawen01.png")
		spr_right:setAnchorPoint(ccp(0.5,0.5))
		spr_right:setPosition(ccp(480,-18))
		spr_right:setFlipX(true)
		node:addChild(spr_right)

		local label = CCLabelIF:call("create1", text)
		label:call("setColor", cc.c3b(236,220,170))
		label:call("setFontSize", 18)
		label:call("setAnchorPoint",ccp(0.5,0))
		label:setPosition(ccp(320,-30))
		node:addChild(label)
		node:setContentSize(cc.size(640,70))
		return node
	end

	local function createLabel(text)
		local node = cc.Node:create()
		local label = CCLabelIF:call("create1", text)
		label:call("setFontSize", 16)
		label:call("setDimensions",cc.size(500,0))
		label:call("setAnchorPoint",ccp(0,1))
		label:call("setHorizontalAlignment",cc.TEXT_ALIGNMENT_CENTER)
		label:call("setVerticalAlignment",cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
		label:setPositionX(60)
		node:addChild(label)
		local _height = label:call("getContentSize").height
		node:setContentSize(cc.size(640,_height+20))
		return node
	end
	local height = 0
	for k,v in pairs(data or {}) do
		local showType = v.type
		local des = v.des
		if showType == 0 then
			local title = createTitle(des)
			scrollView:addChild(title)
			local addHeight = title:getContentSize().height			
			height = height + addHeight
			title:setPosition(ccp(0,height))
		else
			local label = createLabel(des)
			scrollView:addChild(label)
			local addHeight = label:getContentSize().height			
			height = height + addHeight
			label:setPosition(ccp(0,height))
		end
	end
	local cH = self.ui.m_infoList:getContentSize().height - 10
	scrollView:setContentOffset(ccp(0,cH-height))
	if height < viewSize.height then
		scrollView:setTouchEnabled(false)
	end
end

function DragonBuffView:setScrollView()
	self.scrollView = cc.ScrollView:create()
    self.scrollView:setViewSize(self.ui.m_pScrollNode:getContentSize())
    -- self.scrollView:setClippingToBounds(true)
    -- self.scrollView:setBounceable(true)
    self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.ui.m_pScrollNode:addChild(self.scrollView)
    self.nodeList = CCNode:create()
    self.scrollView:addChild(self.nodeList)

	for i = 1, #self.group do
		self.ui["m_nodeBuff"..i]:removeFromParent()
		self.ui["m_nodeBuff"..i]:setAnchorPoint(cc.p(0, 1))
		self.nodeList:addChild(self.ui["m_nodeBuff"..i])
	end
	self:updateGroupPosition()
end

function DragonBuffView:updateGroupPosition()
	local curTotalHeight = self:getCurTotalHeight()
	local curHeight = curTotalHeight
	for i, v in ipairs(self.posInfo) do
		local height = 0;
		if v.state == 1 then
			height = v.allH
		else
			height = v.titleH
		end
		self.ui["m_nodeBuff"..i]:setPosition(ccp(0, curHeight))
		curHeight = curHeight - height
	end
	self.scrollView:setContentSize(cc.size(self.ui.m_pScrollNode:getContentSize().width, curTotalHeight))
	self.scrollView:setContentOffset(ccp(0, self.ui.m_pScrollNode:getContentSize().height - curTotalHeight))
end

function DragonBuffView:getCurTotalHeight()
	local height = 0
	for i, v in ipairs(self.posInfo) do
		if v.state == 1 then
			height = height + v.allH
		else
			height = height + v.titleH
		end
	end
	return height
end

return DragonBuffView