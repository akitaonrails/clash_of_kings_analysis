--[[ 
    龙列表单元格
 ]]
local DragonListNewCell = class("DragonListNewCell",function ( )
	return cc.Layer:create()
end)
DragonListNewCell.__index = DragonListNewCell

local DragonConfig = require('game.NewDragon.DragonConfig')
local NewDragonFunc = Drequire("game.NewDragon.NewDragonFunc")
local DragonColor={
    [1]="BG_yingxiongpinzhibeiban_bai.png",
    [2]="BG_yingxiongpinzhibeiban_lv.png",
    [3]="BG_yingxiongpinzhibeiban_lan.png",
    [4]="BG_yingxiongpinzhibeiban_zi.png",
    [5]="BG_yingxiongpinzhibeiban_cheng.png",
    [6]="BG_yingxiongpinzhibeiban_jin.png",
}
--返回解锁龙需要的文明类型和等级
local function getDragonUnlockCivilizationTypeAndLevel(dragonId)
    -- 声望类型;声望等级
    local str = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", dragonId, "reputation_condition")
    if str == "" then
        return 0, 0
    end
    local t = string.split(str, ";")
    if #t ~= 2 then
        return 0, 0
    end
    return atoi(t[1]), atoi(t[2])
end

function DragonListNewCell:create( )
	local cell = DragonListNewCell.new()
	Drequire("game.NewDragon.NewDragon_V2.DragonListNewCell_ui"):create(cell)
	cell:initCell()
	return cell
end

function DragonListNewCell:initCell()
	registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)

    local function initTbl(name)
    	self[name] = {}
    	for i=1,4 do
    		local cell = self.ui[string.format("m%s_%d", name, i)]
    		table.insert(self[name],cell)
    	end
    end

    initTbl("_nodeCell")
    initTbl("_cellBg")
    initTbl("_picNode")
    initTbl("_capture")
    initTbl("_lock")
    initTbl("_nodeLevel")
    initTbl("_lvLabel")
    initTbl("_rightTop")
    initTbl("_cornerText")
    initTbl("_nodeStar")
    initTbl("_stateLabel")
    initTbl("_nodeSubType")
    initTbl("_getNode")
    initTbl("_getBtn")
    initTbl("_descLabel")   
    initTbl("_nowLabel")
    initTbl("_totalLabel")
    initTbl("_pieceNode")
    initTbl("_redPoint")
    initTbl("_nodeStarBuff")
    initTbl("_nodeBuff")
    initTbl("_powerLabel")
    initTbl("_pieceSpr")
    initTbl("_flagSpr")
    initTbl("_needCivi")
	initTbl("_nodeOldPower")
	initTbl("_nodePower")
	initTbl("_lblPower")
	initTbl("_sprPower")

    for _, node in ipairs(self._nodeCell) do
        if node then
            node:setUseTouchScale(true)
        end
    end
    return true
end

function DragonListNewCell:refreshCell(info ,idx)
	if info == nil then
		self:setVisible(false)
		return
	end
    
	

	if info.type == 0 then --可升阶Line
		self.ui.m_cellLine:setVisible(false)
		self.ui.m_splitLine:setVisible(true)
		self.ui.m_splitText:setString(getLang("4200142"))	--4200142=可升阶

	elseif info.type == 2 then --不可升阶Line
		self.ui.m_cellLine:setVisible(false)
		self.ui.m_splitLine:setVisible(true)
		self.ui.m_splitText:setString(getLang("4200143"))	--4200143=不可升阶

	else --数据
		self.dragonIds={}
		self.dragonUuids={}
		self.ui.m_splitLine:setVisible(false)
		self.ui.m_cellLine:setVisible(true)
        self.ui.m_splitLine:setVisible(false)
        local dataTbl = info.data
		local dataSize = #dataTbl
        self._parent = info.parent
        self.eggPieceId={}
		self.eggNeedNum={}		
		for i = 1,4 do
			--数据清空，避免刷新后乱序导致信息错误显示
        	self._nodeCell[i]:setVisible(false)
        	self._redPoint[i]:setVisible(false)
			self._flagSpr[i]:setVisible(false)
			self._lvLabel[i]:setString("")
			self._stateLabel[i]:setString("")
			self._getBtn[i]:setVisible(true)
			self._descLabel[i]:setString("")
			self._nowLabel[i]:setString("")
			self._totalLabel[i]:setString("")
			self._powerLabel[i]:setString("")
			self._needCivi[i]:setString("")
			
        	if i <= dataSize then
        		self._nodeCell[i]:setVisible(true)
        		self.dragonIds[#self.dragonIds+1] = dataTbl[i].baseId
        		self.dragonUuids[#self.dragonUuids+1] = dataTbl[i].uuid
        		local baseInfo  = dataTbl[i].baseInfo
        		local eggPieceId
        		local eggNeedNum
        		if baseInfo.egg_piece_id == nil then
        			--填充假数据
        			self.eggPieceId[#self.eggPieceId+1] = ""
	        		self.eggNeedNum[#self.eggNeedNum+1] = ""
        		else
	        		local tbl = string.split(baseInfo.egg_piece_id, ";")
		            eggPieceId = tonumber(tbl[1])
		            eggNeedNum = tonumber(tbl[2])

	        		self.eggPieceId[#self.eggPieceId+1] = eggPieceId
	        		self.eggNeedNum[#self.eggNeedNum+1] = eggNeedNum
	        	end

				local m_baseId = self.dragonIds[i]
				if m_baseId ==  "109000" then 
					LuaScriptGuideController:getInstance():addUI("DragonMain_INF_2",self._nodeCell[i])
					LuaScriptGuideController:getInstance():addUI("First_Dragon_Item",self._nodeCell[i])
				end
        		if dataTbl[i].obtain == 1 then --已解锁
        			local dragonInfo = DragonController:call("getDragonInfoByUuid", dataTbl[i].uuid)
        			if dragonInfo ~= nil then
        				self._lock[i]:setVisible(false)
        				local level = dragonInfo:call("getLevel")
        				local state = dragonInfo:call("getState")
        				local power = CC_CMDITOA(dragonInfo:call("getPower"))
        				local name = dragonInfo:call("getName")
        				local NickName = dragonInfo:call("getNickName")
						local headPic = dragonInfo:call("getHeadPic")
						local nameArr = string.split(headPic,".")
						headPic = nameArr[1].."_new.png"

                        -- 品质
                        local color = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", m_baseId, "color"))
                        local sprBG = DragonColor[color+1]
                        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprBG)
                        if sf then
                            self._cellBg[i]:setSpriteFrame(sf)
						end

        				local Spr = CCLoadSprite:call("createSprite","ICON_ranking_sd.png")
						self._pieceNode[i]:removeAllChildren()		
						self._pieceNode[i]:addChild(Spr)

						self._needCivi[i]:setString("")
        				if state == DragonState.Normal then
        					self._getBtn[i]:setVisible(false)
        					self._lvLabel[i]:setString("Lv."..level)
							if PowerCtrl:getInstance():isOpenDragonPower() then
								self._nodeOldPower[i]:setVisible(false)
								self._nodePower[i]:setVisible(true)
								local powerNew = DragonController:getSingleDragonPower(dragonInfo)
								self._lblPower[i]:setString(CC_CMDITOA(powerNew))
							else
								self._nodeOldPower[i]:setVisible(true)
								self._nodePower[i]:setVisible(false)
        						self._powerLabel[i]:setString(tostring(power))
							end
							local spritePic = CCLoadSprite:call("createSprite", headPic)
							spritePic:setPosition(0,60)
							self._picNode[i]:removeAllChildren()
        					self._picNode[i]:addChild(spritePic)

							local outSide = dragonInfo:call("getInMarch")
							if outSide then
								self._descLabel[i]:setString(getLang("105150")) --出征
							else
								local flag = dragonInfo:call("getUseFlag")
								if flag == 1 then
									local buildUuid = dragonInfo:call("getBuildingUuid")
									if buildUuid == "" then 
										self._descLabel[i]:setString(getLang("115333")) --驻守
									else
										self._descLabel[i]:setString(getLang("52512727")) --52512727=护城
									end
								else
									self._descLabel[i]:setString(getLang("153591")) --空闲
								end
							end

					        -- 当前龙是否允许进阶
					        if DragonConfig:isUpgradeOpen(m_baseId, level) then
					            local dragonStage = dragonInfo:call("getGrade")             --当前阶
					            local dragonMaxGrade = dragonInfo:call("getMaxGrade")       --当前最大阶
					            if dragonStage < dragonMaxGrade then
					                self._redPoint[i]:setVisible(true)
					            end
                                if dragonStage > 0 then
                                    self._flagSpr[i]:setVisible(true)
                                end
					        end
					    elseif state == DragonState.Hatching or state == DragonState.Hatched then
					    	self._getBtn[i]:setVisible(true)
					    	self._redPoint[i]:setVisible(true)
					    	self._lvLabel[i]:setString("Lv."..level)
        					if PowerCtrl:getInstance():isOpenDragonPower() then
								self._nodeOldPower[i]:setVisible(false)
								self._nodePower[i]:setVisible(true)
								local powerNew = DragonController:getSingleDragonPower(dragonInfo)
								self._lblPower[i]:setString(CC_CMDITOA(powerNew))
							else
								self._nodeOldPower[i]:setVisible(true)
								self._nodePower[i]:setVisible(false)
        						self._powerLabel[i]:setString(tostring(power))
							end
        					local spritePic = CCLoadSprite:call("createSprite", headPic)
							spritePic:setPosition(0,80)
							self._picNode[i]:removeAllChildren()
        					self._picNode[i]:addChild(spritePic)

        					if state == DragonState.Hatching then
        						CCCommonUtilsForLua:setButtonTitle(self._getBtn[i], getLang("139057"))	--139057=孵化中
                                self._nowLabel[i]:setVisible(false)
								self._totalLabel[i]:setVisible(false)
								self._needCivi[i]:setVisible(false)
        					else
        						CCCommonUtilsForLua:setButtonTitle(self._getBtn[i], getLang("160299"))	--160299=激活
                                self._nowLabel[i]:setVisible(false)
                                self._totalLabel[i]:setVisible(false)
        					end
        				end
        			end
        		else --未解锁的
        			self._lock[i]:setVisible(true)
        			self._nodeLevel[i]:setVisible(false)
        			self._getBtn[i]:setVisible(true)
					-- 头像
        			local headSpr = CCLoadSprite:call("createSprite", string.format("%s.png", baseInfo.head_icon))
					headSpr:setPosition(ccp(0,80))
					self._picNode[i]:removeAllChildren()
	            	self._picNode[i]:addChild(headSpr)
					CCCommonUtilsForLua:call("setSpriteGray",headSpr,true)

					-- 文明解锁龙
        			if CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", m_baseId, "reputation_condition")~= "" then
						self._pieceSpr[i]:setVisible(false)
						self._pieceNode[i]:removeAllChildren()
						self._nowLabel[i]:setString("")
			            self._totalLabel[i]:setString("")
        				local needType, needLevel = getDragonUnlockCivilizationTypeAndLevel(m_baseId)
			            local curType = CivilizationController:getCivilizationType()
			            local curLevel = CivilizationController:getCurCivilizationPrestigeLevel()  -- 当前文明等级
			            local civData = CivilizationController:getCivilizationXMLData()    -- 文明数据
			            local needName = ""
			            if civData and civData[needType] then
			                needName = getLang(civData[needType].name) -- 文明名称
			            end
						
			            if curType ~= needType then
                            self._needCivi[i]:setString(getLang("169871") .. " " .. needName)		--169871=需求
			                CCCommonUtilsForLua:setButtonTitle(self._getBtn[i], getLang("221005"))	--221005=获取途径
			            else
							local levelData = CivilizationController:getReputationLevelDatabyLevel(needLevel)
							local needLevelName = ""
							if levelData and levelData.dialog then
								if levelData.value then
									self._needCivi[i]:setString(string.format("%s %s%s", needName, getLang(levelData.dialog), getLang(levelData.value)))
								else
									self._needCivi[i]:setString(string.format("%s %s", needName, getLang(levelData.dialog)))
								end
							else
								self._needCivi[i]:setString(needName)
							end
							CCCommonUtilsForLua:setButtonTitle(self._getBtn[i], getLang("175229"))	--175229=激活
			                if curLevel >= needLevel then
			                    self._needCivi[i]:setColor(cc.c3b(50, 155, 100))
			                else
			                    self._needCivi[i]:setColor(cc.c3b(244,25,25))
			                end
			            end
					-- 龙晶解锁龙
        			elseif baseInfo.egg_piece_id then
						self._needCivi[i]:setString("")
			            local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(eggPieceId))
			            local curNum = 0
			            if toolInfo ~= nil and toolInfo:call("getCNT") > 0 then
			                curNum = toolInfo:call("getCNT")
			            end
			            local pic = CCCommonUtilsForLua:call("getIcon", tostring(toolInfo:getProperty("itemId")))
			            local spritePic = CCLoadSprite:call("createSprite", pic)
			            spritePic:setScale(0.56)
			            self._pieceNode[i]:removeAllChildren()
			            self._pieceNode[i]:addChild(spritePic)

			            local m_eggId = baseInfo.egg_id
			            local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(m_eggId))
			            local eggcnt = 0
			            if tinfo then
			                eggcnt = tinfo:call("getCNT")
			            end
			            self._nowLabel[i]:setString(CC_ITOA_K(curNum))
			            self._totalLabel[i]:setString("/"..CC_CMDITOA(eggNeedNum))
			            if curNum >= eggNeedNum or eggcnt > 0 then
			            	self._lock[i]:setVisible(false)
			                self._nowLabel[i]:setColor(cc.c3b(50, 155, 100))
			                self._totalLabel[i]:setColor(cc.c3b(50, 155, 100))
			                if eggcnt > 0 then
			                	CCCommonUtilsForLua:setButtonTitle(self._getBtn[i], getLang("139103"))	--139103=孵化
							else
								CCCommonUtilsForLua:setButtonTitle(self._getBtn[i], getLang("146314"))	--146314=激活
			               	end
			            else
			                self._nowLabel[i]:setColor(cc.c3b(252, 238, 100))
			                self._totalLabel[i]:setColor(cc.c3b(252, 238, 100))
			                CCCommonUtilsForLua:setButtonTitle(self._getBtn[i], getLang("110259"))		--110259=获取碎片
			            end
        			end
        		end
        	end
        end
	end
end

function DragonListNewCell:onTouchBegan(x,y)
	self.m_index = nil
	if not self:isVisible(true) then
        return false
    end
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    self._clickCellIndex = 0
    if touchInside(self.ui.m_baseLayer, x, y) then
        if self.ui.m_nodeCell_1:isVisible(true) and touchInside(self.ui.m_nodeCell_1, x, y) then
            self._clickCellIndex = 1
        elseif self.ui.m_nodeCell_2:isVisible(true) and touchInside(self.ui.m_nodeCell_2, x, y) then
            self._clickCellIndex = 2
        elseif self.ui.m_nodeCell_3:isVisible(true) and touchInside(self.ui.m_nodeCell_3, x, y) then
            self._clickCellIndex = 3
        elseif self.ui.m_nodeCell_4:isVisible(true) and touchInside(self.ui.m_nodeCell_4, x, y) then
            self._clickCellIndex = 4
        end

        if self._clickCellIndex > 0 and self._clickCellIndex <= 4 then
            local node = self._nodeCell[self._clickCellIndex]
            if node then
                node:setTouchScaled(true)
            end
        end

        return true
    end
    return false
end

function DragonListNewCell:onTouchMoved(x,y)
	if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function DragonListNewCell:onTouchEnded(x,y)
    for _, node in ipairs(self._nodeCell) do
        if node then
            node:setTouchScaled(false)
        end
    end

	if self.touchMoved then
        return 
    end

    if self._parent == nil then
    	return
    end
    
    if touchInside(self._parent.ui.m_pNodeBotTouchArea, x, y) then
        return 
    end
    if self._clickCellIndex > 0 and touchInside(self.ui.m_baseLayer, x, y) then
    	--如果拥有就直接打开
    	if self.dragonUuids[self._clickCellIndex] ~= "" then
    		local DragonCave_New = myRequire("game.NewDragon.NewDragon_V2.DragonCave_New_V2")
            local view = DragonCave_New:create({uuid = self.dragonUuids[self._clickCellIndex], baseId = self.dragonIds[self._clickCellIndex], parent = self._parent})
            PopupViewController:call("addPopupInView", view)
            return
    	end

    	if CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", self.dragonIds[self._clickCellIndex], "reputation_condition") == "" then
            --如果有龙蛋未使用跳转到背包
            local eggId = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", self.dragonIds[self._clickCellIndex], "egg_id")
            local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(eggId))
            if toolInfo ~= nil then
                if toolInfo:call("getCNT") > 0 then
					DragonManager.openDragonBag()
                    return
                end
            end

            --如果龙蛋有碎片未合成跳转到背包          
            local eggPiece = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", self.dragonIds[self._clickCellIndex], "egg_piece_id")
            local eggPieceTbl = string.split(eggPiece, ";")
            if #eggPieceTbl == 2 then
                local pieceInfo = ToolController:call("getToolInfoByIdForLua", tonumber(eggPieceTbl[1]))
                if pieceInfo ~= nil then
                    if pieceInfo:call("getCNT") > tonumber(eggPieceTbl[2]) then
						DragonManager.openDragonBag()
                        return
                    end
                end
            end        
        end
        
        local DragonCave_New = myRequire("game.NewDragon.NewDragon_V2.DragonCave_New_V2")
        local view = DragonCave_New:create({uuid = "", baseId = self.dragonIds[self._clickCellIndex], parent = self._parent})
        PopupViewController:call("addPopupInView", view)
    end
end

function DragonListNewCell:useEgg( baseId ,index)
	local eggId = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", baseId, "egg_id")
    local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(eggId))
    if toolInfo and toolInfo:call("getCNT") > 0 then
        ToolController:call("useTool", tonumber(eggId), 1, true)
    end
end

-- 点击按钮
function DragonListNewCell:onClick(index)
	if self.dragonUuids[index] ~= "" then
		local dragonInfo = DragonController:call("getDragonInfoByUuid", self.dragonUuids[index])
		if dragonInfo == nil then return end

        local DragonCave_New = myRequire("game.NewDragon.NewDragon_V2.DragonCave_New_V2")
        local view = DragonCave_New:create({uuid = self.dragonUuids[index], baseId = self.dragonIds[index], parent = self._parent})
        PopupViewController:call("addPopupInView", view)
		return
	end
	
	if CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", self.dragonIds[index], "reputation_condition") == "" then
		local function checkHaveEgg()
			local res = false
			local eggId = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", self.dragonIds[index], "egg_id")
			local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(eggId))
			if toolInfo and toolInfo:call("getCNT") > 0 then
				res = true
			end
			return res	
		end

		local function checkEggPieceEnough()
			local toolInfo1 = ToolController:call("getToolInfoByIdForLua", tonumber(self.eggPieceId[index]))
			local curNum = 0
			if toolInfo1 then
				curNum = toolInfo1:call("getCNT")
			end
			local m_curEggNum = curNum
			return m_curEggNum >= self.eggNeedNum[index]
		end
		
		if checkHaveEgg() then -- 是否有龙蛋
            self:useEgg(self.dragonIds[index],index)
            
		elseif checkEggPieceEnough() then    --是否有足够的碎片龙晶
            local eggPiece = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", self.dragonIds[index], "egg_piece_id")
            local eggPieceTbl = string.split(eggPiece, ";")
            local direct = false
            if #eggPieceTbl == 2 then
                -- 先合成 再使用龙蛋 
                local targetId = CCCommonUtilsForLua:call("getPropByIdGroup","goods", tostring(eggPieceTbl[1]), "para1")
                if targetId ~= "" then
                    direct = true
                    ToolController:call("useToolForFuse", tonumber(eggPieceTbl[1]), 1, true, tostring(targetId))
                end
            end
			
            if direct == false then
				DragonManager.openDragonBag()
			elseif direct and checkHaveEgg() then
				self:useEgg(self.dragonIds[index],index)
			end
        else
            self.m_getMethodId = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", self.dragonIds[index], "egg_id")
			if self.m_getMethodId ~= "" then
                local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
                PopupViewController:addPopupView(ItemGetMethodView:create(self.m_getMethodId))
            end
        end
    else
        local needType, needLevel = getDragonUnlockCivilizationTypeAndLevel(self.dragonIds[index])
        local curType = CivilizationController:getCivilizationType()
        local curLevel = CivilizationController:getCurCivilizationPrestigeLevel()  -- 当前文明等级
        if needType ~= curType then
            CCCommonUtilsForLua:call("flyText", getLang("169872"))	--169872=文明不符，请先切换至对应文明再尝试
        else
            if curLevel >= needLevel then -- 等级达到 解锁
                local cmd = myRequire("game.command.DragonCivUnlockCmd").create(self.dragonIds[index])
                cmd:send()
            else
                CCCommonUtilsForLua:call("flyText", getLang("169870"))	--169870=声望等级不足
            end
        end
    end
end

function DragonListNewCell:onClickGet_1(  )
    self:onClick(1)
end

function DragonListNewCell:onClickGet_2(  )
    self:onClick(2)
end

function DragonListNewCell:onClickGet_3(  )
    self:onClick(3)
end

function DragonListNewCell:onClickGet_4(  )
    self:onClick(4)
end

return DragonListNewCell