-- @Author: yanwei
-- @Date:   2020-07-20 14:39:18
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-07-23 16:07:34
-- 装备强化转移界面
local EquipmentDetailMove = class('EquipmentDetailMove', PopupBaseView)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentDetailMove:create(  )
	local ret = EquipmentDetailMove.new()
    Drequire("game.equipment.EquipmentDetailMove.EquipmentDetailMove_ui"):create(ret, 1)
    if ret:initView() then
    	return ret
    end
end

function EquipmentDetailMove:ctor()
	self.strenOp = false
	self.holeOp = false
	self.rpOp = false
end

function EquipmentDetailMove:initView(  )
	if FunOpenController:isUnlock("fun_enhanceTran", true) == false then
		return false
	end
	CCLoadSprite:call("doResourceByCommonIndex", 2, true)
	CCLoadSprite:call("loadDynamicResourceByName", "equipment")
	
	self:registerTouchFuncs()
	self.m_equipInfo = {} --三个位置装备信息
	self.m_goodsCount = 0 -- 消耗对应道具数量
	self.ui.m_titleTxt:setString(getLang('10200262'))--10200262=强化转移
	self.ui.m_equipDes1:setString(getLang('10200263'))--10200263=转移装备
	self.ui.m_equipDes2:setString(getLang('10200264'))--10200264=目标装备
	self.ui.m_equipDes3:setString(getLang('132146'))--132146=预览
	self.ui.m_msgLabel1:setString(getLang('10200266'))--10200266=转移装备和目标装备必须处于未穿戴状态
	self.ui.m_msgLabel2:setString(getLang('10200267'))--10200267=转移装备和目标装备颜色必须一样
	self.ui.m_msgLabel3:setString(getLang('10200268'))--10200268=转移装备的强化等级必须大于目标装备
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnMove, getLang("10200269")) -- 10200269=开始转移
	self.ui.m_btnMove:setEnabled(false)

	self:updateItem(1)
	self:updateItem(2)
	self:updateItem(3)
	self:initCostList()
	--宝石孔 & 随机属性消耗
	self:initOtherCost()
	self:initAbandonList()
	return true
end

function EquipmentDetailMove:initCostList()
	-- equipment_strengthen_move
	-- <ItemSpec id="41749001" lv="1" color="0" goodsid="36005474" num="1"/>
	local data = CCCommonUtilsForLua:getGroupByKey("equipment_strengthen_move")
	self.m_costList = {}
	for key, value in pairs(data) do
		value.color = tonumber(value.color)
		if not self.m_costList[value.color] then
			self.m_costList[value.color] = {}
		end

		value.num = tonumber(value.num)
		value.lv = tonumber(value.lv)
		self.m_costList[value.color][value.lv] = value
	end
end

function EquipmentDetailMove:initOtherCost()
	self.m_goodsId1 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "equip_transfer_strgth", "k1")
	self.m_goodsId2 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "equip_transfer_strgth", "k3")

	local k2 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "equip_transfer_strgth", "k2")
	local k4 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "equip_transfer_strgth", "k4")

	self.holeCostList = splitString(k2, ";")
	self.rpCostList = splitString(k4, ";")

	local icon = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", self.m_goodsId1, "icon")..".png"
	local iconSpr = CCLoadSprite:createSprite(icon, RewardTypeConfig.R_GOODS)
	iconSpr:setScale(0.7)
	self.ui.m_goodsIconNode1:removeAllChildren()
	self.ui.m_goodsIconNode1:addChild(iconSpr)

	local icon = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", self.m_goodsId2, "icon")..".png"
	local iconSpr = CCLoadSprite:createSprite(icon, RewardTypeConfig.R_GOODS)
	iconSpr:setScale(0.7)
	self.ui.m_goodsIconNode2:removeAllChildren()
	self.ui.m_goodsIconNode2:addChild(iconSpr)

	local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_goodsId1))
	local count = tinfo and tinfo:call("getCNT") or 0
	self.ui.m_lblCur1:setString(count)

	local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_goodsId2))
	local count = tinfo and tinfo:call("getCNT") or 0
	self.ui.m_lblCur2:setString(count)
end

function EquipmentDetailMove:getCost(level, color)
	if self.m_costList and self.m_costList[color] then
		local data = self.m_costList[color][level]
		if data then
			return data.goodsid, data.num
		end
	end
end

function EquipmentDetailMove:initAbandonList()
	local data = CCCommonUtilsForLua:getGroupByKey("equipment_strengthen_remove")
	self.m_abandonList = {}
	for key, value in pairs(data) do
		self.m_abandonList[atoi(value.equipment_id)] = true
	end
end

function EquipmentDetailMove:updateItem(pos, isMoveDone)
	-- 刷新三个位置
	local info = self.m_equipInfo[pos]
	if info then
		local uuid = info:call('getUuid')
		self.ui['m_equipShow'..pos]:setVisible(true)
		local picNode = self.ui['m_picNode'..pos]
		picNode:removeAllChildren()
		local size = 100
		local data = {
			eUuid = uuid,
			size = size,
			noStrengthLv = 1,
			labelLevel = self.ui['m_equipLabel'..pos],
		}

		if pos == 3 and self.holeOp then
			data.holes = self.m_equipInfo[1]:call("getHoles")
			data.gems = ""
		end

		Drequire("game.equipment.EquipmentIcon"):createByNodeAndData(picNode, data)
		
		if pos < 3 then
			self.ui["m_addSpr"..pos]:setVisible(false)
		end

	    -- 强化等级
	    local _eStrengthLv = info:call("getStrengthLevel")
		if pos == 3 then
			if isMoveDone or (not self.strenOp) then
				info = self.m_equipInfo[2]
			else
				info = self.m_equipInfo[1]
			end

			if info then
				_eStrengthLv = info:call("getStrengthLevel")
			end
			
			self:updateCost()
		end
		
        if _eStrengthLv > 0 then
            local _strLvPicName = string.format("equipment_strength_%d.png", _eStrengthLv)
            if CCLoadSprite:call("getSF", _strLvPicName) then
                local _spr = CCLoadSprite:createSprite(_strLvPicName)
                local _gemPosX = size / 2 - 10
                local _gemPosY = size / 2
                _spr:setPosition(-_gemPosX, _gemPosY)
                picNode:addChild(_spr)
            end
        end
	else
		self.ui['m_equipShow'..pos]:setVisible(false)
		self.ui['m_picNode'..pos]:removeAllChildren()
		if pos < 3 then
			self.ui["m_addSpr"..pos]:setVisible(true)
		end
	end
end

function EquipmentDetailMove:isEquip1Valid(info)
    --转移装备需要类型: 非穿戴+非龙晶+(有孔位||有重铸属性||有强化等级)+排除配置表
    if info:call("getBeOn") == false and info:call("getSite") ~= 6 and not self.m_abandonList[info:call("getEquipId")] then
		local isCanStrength = info:call("getCanStrength") and isFunOpenByKey("equipment_strengthen")
		local strenLv = info:call("getStrengthLevel")
		local holes = info:call("getHoles")
		local dias = info:getProperty("showDias")
		local extraCount = info:getProperty("extraCount")
		--有孔位||有重铸属性||有强化等级
		return (isCanStrength and strenLv > 0) or (holes ~= "") or (#dias > extraCount)
	end
end

function EquipmentDetailMove:isEquip2Valid(info)
    --目标装备需要类型：非穿戴+非龙晶+排除配置表+已选为转移装备+颜色与1相同
	if info:call("getBeOn") == false and info:call("getSite") ~= 6 and not self.m_abandonList[info:call("getEquipId")] and self.m_equipInfo[1]
		and info:call("getUuid") ~= self.m_equipInfo[1]:call("getUuid")
		and info:call("getColor") == self.m_equipInfo[1]:call("getColor") then
		return true
	end
end

function EquipmentDetailMove:onClickEquip( sender )
	-- 选择装备
	local tag = tonumber(sender:getTag())
	if tag == 2 and not self.m_equipInfo[1] then
		LuaController:flyHint("", "", getLang("10200272"))   --10200272=必须先选转移装备，再选目标装备
		return
	end

	-- 装备筛选条件
	local filterFunc = nil
	if tag == 1 then
		filterFunc = function (info)
			return self:isEquip1Valid(info)
		end
	elseif tag == 2 then
		filterFunc = function (info)
			return self:isEquip2Valid(info)
		end
	end

	-- 选择装备回调
	-- 1和2的回调逻辑改动较大，分开写
	if tag == 1 then
		local callback = function (info)
			self.m_equipInfo[tag] = info
			self:updateItem(tag)
			if self.m_equipInfo[1] then
				self.m_equipInfo[2] = nil
				self.m_equipInfo[3] = nil
				self.m_previewStrength = nil
				self:unSelectAll()
				self:updateItem(2)
				self:updateItem(3)
			
				self.m_goodsCount = 0
				self.ui.m_lblUse:setString("")
				self.ui.m_lblUse1:setString("")
				self.ui.m_lblUse2:setString("")
				CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnMove, getLang("10200269")) -- 10200269=开始转移
				self.ui.m_btnMove:setEnabled(false)
			end
		end
	
		local view = Drequire('game.equipment.EquipmentDetailMove.EquipmentDMSelect'):create(self.m_equipInfo[tag], callback, filterFunc)
		PopupViewController:addPopupInView(view)
	elseif tag == 2 then
		local callback = function (info)
			-- 10200273=目标装备的强化等级会消失，确定要放置此装备么
			local onConfirm = function ()
				self.m_equipInfo[tag] = info
				self:updateItem(tag)
				if self.m_equipInfo[1] and self.m_equipInfo[2] then
					self.m_equipInfo[3] = self.m_equipInfo[2]
					self.m_previewStrength = self.m_equipInfo[1]
					self:unSelectAll()
					self:updateItem(3)
					
					CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnMove, getLang("10200269")) -- 10200269=开始转移
				end 
			end

			-- if info:call("getStrengthLevel") > 0 then
			-- 	local dialog = YesNoDialog:call("showYesDialog", getLang("10200273"), false, cc.CallFunc:create(onConfirm), false)
			-- else
			onConfirm()
			-- end
		end
	
		local view = Drequire('game.equipment.EquipmentDetailMove.EquipmentDMSelect'):create(self.m_equipInfo[tag], callback, filterFunc, self.m_equipInfo[1]:call("getColor"))
		PopupViewController:addPopupInView(view)
	end
end

function EquipmentDetailMove:getHoleCost()
	if self.m_equipInfo[1] then
		local holes = self.m_equipInfo[1]:call("getHoles")
		local num = 0
		if holes ~= "" then
			num = #(string.split(holes, ";"))
		end
		return atoi(self.holeCostList[num])
	end

	return 0
end

function EquipmentDetailMove:getRpCost()
	if self.m_equipInfo[1] then
		local showDias = self.m_equipInfo[1]:getProperty("showDias") 
		local diaNum = sizen(showDias)
		local extraCount = self.m_equipInfo[1]:getProperty("extraCount")
		local rpNum = diaNum - extraCount
		return atoi(self.rpCostList[rpNum])
	end

	return 0
end

function EquipmentDetailMove:updateCost()
	self.ui.m_lblCur:setString("0")
	
	local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_goodsId1))
	local count = tinfo and tinfo:call("getCNT") or 0
	self.ui.m_lblCur1:setString(count)

	local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_goodsId2))
	local count = tinfo and tinfo:call("getCNT") or 0
	self.ui.m_lblCur2:setString(count)

	if self.m_equipInfo[1] and self.m_equipInfo[2] then
		local valid = true
		local select = false
		
		local level = self.m_equipInfo[1]:call("getStrengthLevel")
		local color = self.m_equipInfo[1]:call("getColor")
		self.m_goodsId, self.m_goodsCount = self:getCost(level, color)
		if self.m_goodsId and self.strenOp then
			local icon = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", self.m_goodsId, "icon")..".png"
			local iconSpr = CCLoadSprite:createSprite(icon, RewardTypeConfig.R_GOODS)
			iconSpr:setScale(0.7)
			self.ui.m_goodsIconNode:removeAllChildren()
			self.ui.m_goodsIconNode:addChild(iconSpr)
	
			self.ui.m_lblUse:setString(self.m_goodsCount)
			local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_goodsId))
			local count = tinfo and tinfo:call("getCNT") or 0
			self.ui.m_lblCur:setString(count)

			if count >= self.m_goodsCount then
				self.ui.m_lblCur:setColor(cc.c3b(255, 255, 255))
			else
				self.ui.m_lblCur:setColor(cc.c3b(255, 0, 0))
				valid = false
			end

			select = true
		end

		if self.holeOp then
			local cost = self:getHoleCost()
			self.ui.m_lblUse1:setString(cost)
			
			if count >= cost then
				self.ui.m_lblCur1:setColor(cc.c3b(255, 255, 255))
			else
				self.ui.m_lblCur1:setColor(cc.c3b(255, 0, 0))
				valid = false
			end

			select = true
		end

		if self.rpOp then
			local cost = self:getRpCost()
			self.ui.m_lblUse2:setString(cost)

			if count >= cost then
				self.ui.m_lblCur2:setColor(cc.c3b(255, 255, 255))
			else
				self.ui.m_lblCur2:setColor(cc.c3b(255, 0, 0))
				valid = false
			end

			select = true
		end

		-- local equipValid = self:isEquip1Valid(self.m_equipInfo[1]) and self:isEquip2Valid(self.m_equipInfo[2])
		-- self.ui.m_btnMove:setEnabled(equipValid and count >= self.m_goodsCount)
		self.ui.m_btnMove:setEnabled(valid and select)
	end
end

function EquipmentDetailMove:onClickPreview(  )
	if self.m_equipInfo[3] then
		self.ui.m_previewNode:setVisible(true)
		local minfo = self.m_equipInfo[2]
		local nameStr = _lang(minfo:call('getName'))
		local strengthLevel = minfo:call('getStrengthLevel')
		
		if isFunOpenByKey("equipment_strengthen") then
			local firstInfo = self.strenOp and self.m_previewStrength or self.m_equipInfo[2]
	    	strengthLevel = firstInfo:call('getStrengthLevel')
	        nameStr = nameStr..'+'..strengthLevel
	    end
	    self.ui.m_nameLabel:setString(nameStr)
		
		if minfo:call('getSuitId') == 0 or not isFunOpenByKey("suit") then
	        self.ui.m_lvLabel:setString(_lang("102203").." "..minfo:call('getLevel'))
	    else 
	        self.ui.m_lvLabel:setString(_lang("102203").. " "..minfo:call('getLevel'))
	    end
        --属性
        local isCanStrength = minfo:call('getCanStrength') and isFunOpenByKey("equipment_strengthen")
	    local diags = minfo:getProperty('showDias')
        local height = 0
        self.ui.m_nodePros:removeAllChildren()

		local effectMap = {}
		local extraCount = minfo:getProperty("extraCount")
		local firstDiag = self.m_equipInfo[1]:getProperty('showDias')
		local cnt = self.rpOp and #firstDiag or #diags

        for i = 1, cnt do
			if self.rpOp and i > extraCount then
				local tmpInfo = self.m_equipInfo[1]:call('getBuffStr', i, strengthLevel)
				table.insert(effectMap, {name = getLang(firstDiag[i]), value = tmpInfo})
			else
				local tmpInfo = minfo:call('getBuffStr', i, strengthLevel)
				table.insert(effectMap, {name = getLang(diags[i]), value = tmpInfo})
			end
        end

        if CCCommonUtilsForLua:isFunOpenByKey("gem") and not self.holeOp then
            local eHole = {}
            local eGems = {}
            eHole = EquipmentGemController:getEquipHoles(minfo:call("getHoles"))
            eGems = EquipmentGemController:getEquipGems(minfo:call("getGems"))
        
            for i = 1, 3 do
                if eHole[i] and eGems[i] then
                    table.insert(effectMap, {name = getLang(eGems[i].effect_dialog), value = EquipmentGemController:getGemEffectValue(eGems[i], true)})
                end
            end
		end
		
        for i, effect in ipairs(effectMap) do
            local item = Drequire('game.equipment.EquipmentDetailMove.EquipmentDMProsItem'):create()
			item:setParams({width = 350, scale = 0.8})
			self.ui.m_nodePros:addChild(item)
            item:setVisible(true)
            height = height-item:getBoundingBox().height
            item:setPosition(cc.p(50, height))
            item:refresh(effect)
        end
	end
end

-- 0转移等级  1宝石孔位转移 2随机属性转
function EquipmentDetailMove:getTypeList()
	local typeList = {}
	if self.strenOp then
		table.insert(typeList, 0)
	end

	if self.holeOp then
		table.insert(typeList, 1)
	end

	if self.rpOp then
		table.insert(typeList, 2)
	end

	return table.concat(typeList, ";")
end

function EquipmentDetailMove:onClickMove(  )
	-- 转移
	--10200270=装备强化转移将会消耗强化转移书和转移装备的强化等级，确认要转移么？
	--671764=装备孔位转移将会消耗孔位转移书和转移装备的所有孔位，确认要转移么？
	--671765=装备重铸转移将会消耗重铸转移书和转移装备的所有随机属性，确认要转移么？
	local function confirm()
		if self.m_equipInfo[1] and self.m_equipInfo[2] then
			local fromUuid = self.m_equipInfo[1]:call("getUuid")
			local toUuid = self.m_equipInfo[2]:call("getUuid")
			local typeList = self:getTypeList()
			local cmd = Drequire("game.equipment.EquipmentDetailMove.EquipmentMoveCommand").create(fromUuid, toUuid, typeList)
			cmd:send()
		end
	end

	local stack = {}
	if self.strenOp then
		table.insert(stack, "10200270")
	end

	if self.holeOp then
		table.insert(stack, "671764")
	end

	if self.rpOp then
		table.insert(stack, "671765")
	end
	local continue
	continue = function()
		local callback = continue
		if #stack == 1 then callback = confirm end
		if #stack > 0 then
			YesNoDialog:call("showYesDialog", getLang(table.remove(stack, 1)), false, cc.CallFunc:create(callback), false)
		end
	end

	continue()
end

function EquipmentDetailMove:refreshView(paramsDict)
	--[[
		*  fromUuid：要转移出的强化装备uuid
		*  toUuid：要转移入的强化装备uuid
		*  fromStrLevel: 转移出装备的新强化等级
		*  toStrLevel：转移入的装备的新强化等级
	]]
	local params = dictToLuaTable(paramsDict)

	self.m_equipInfo[1] = EquipmentController:call("getMyEquipInfoByUuid", params.fromUuid)
	self.m_equipInfo[2] = EquipmentController:call("getMyEquipInfoByUuid", params.toUuid)
	self.m_equipInfo[3] = self.m_equipInfo[2]
	self.m_previewStrength = self.m_equipInfo[2]
	
	-- if self.m_equipInfo[1] and self.m_equipInfo[2] then
	-- 	self.m_equipInfo[1]:call("setStrengthLevel", atoi(params.fromStrLevel))
	-- 	self.m_equipInfo[2]:call("setStrengthLevel", atoi(params.toStrLevel))
	-- 	self.m_previewStrength = self.m_equipInfo[2]
	-- end

	self:unSelectAll()
	-- 刷新物品数量
	local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_goodsId))
	local count = tinfo and tinfo:call("getCNT") or 0
	self.ui.m_lblCur:setString(count)

	local tinfo1 = ToolController:call("getToolInfoForLua", tonumber(self.m_goodsId1))
	local count = tinfo1 and tinfo1:call("getCNT") or 0
	self.ui.m_lblCur1:setString(count)

	local tinfo2 = ToolController:call("getToolInfoForLua", tonumber(self.m_goodsId2))
	local count = tinfo2 and tinfo2:call("getCNT") or 0
	self.ui.m_lblCur2:setString(count)

	self:playSuccessEffect()

	self.m_goodsCount = 0
	self.ui.m_lblUse:setString("")
	self.ui.m_lblUse1:setString("")
	self.ui.m_lblUse2:setString("")

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnMove, getLang("160656")) -- 160656=已完成
	self.ui.m_btnMove:setEnabled(false)
end

function EquipmentDetailMove:playSuccessEffect()
	if self.m_spine1 then
		self.m_spine1:setAnimation(0, "set", false)
	else
		local fileUtils = cc.FileUtils:getInstance()
		local dpath = fileUtils:getWritablePath() .. "dresource/"
		local json = dpath .. "skinparticle/gem.json"
		local atlas = dpath .. "sk_EquipmentGemSpine_face.atlas"
		if fileUtils:isFileExist(json) and fileUtils:isFileExist(atlas) then
			self.m_spine1 = IFSkeletonAnimation:call("create", json, atlas)
			if self.m_spine1 then
				self.ui.m_equipShow1:addChild(self.m_spine1)
				self.m_spine1:setAnimation(0, "set", false)
			end
		end
	end

	self.ui.m_equipShow2:removeChildByTag(25)
	self.ui.m_equipShow2:stopAllActions()
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
	local plistPath = rootPath.."skinparticle/"
	for i=0,2 do -- 显示粒子特效
		local particle = ParticleController:call("createParticleForLua", plistPath .. "modianjihuo_" .. i)
		if particle then
			particle:setContentSize(cc.size(1000, 1000))
			particle:setTag(25)
			self.ui.m_equipShow2:addChild(particle)
		end
	end
	self.ui.m_equipShow2:setScale(1.0)
	local scale_to = cc.ScaleTo:create(0.3,1.3,1.3)
	local scale_back = cc.ScaleTo:create(0.15,1,1)
	local callback = cc.CallFunc:create(function ()
		self:updateItem(1)
		self:updateItem(2)
		self:updateItem(3, true)
	end)

	local seq = cc.Sequence:create(scale_to, scale_back, callback)
	self.ui.m_equipShow2:runAction(seq)
end

function EquipmentDetailMove:onClickGet()
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_goodsId)
	if view then
		PopupViewController:call("addPopupView", view)
	end
end

function EquipmentDetailMove:onClickGet1()
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_goodsId1)
	if view then
		PopupViewController:call("addPopupView", view)
	end
end

function EquipmentDetailMove:onClickGet2()
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_goodsId2)
	if view then
		PopupViewController:call("addPopupView", view)
	end
end

function EquipmentDetailMove:check2EquipEmpty()
	if not self.m_equipInfo[1] or not self.m_equipInfo[2] then
		return true
	end

	return false
end

function EquipmentDetailMove:unSelectAll()
	self.strenOp = false
	self.holeOp = false
	self.rpOp = false

	self.ui.m_yesSprite:setVisible(false)
	self.ui.m_yesSprite1:setVisible(false)
	self.ui.m_yesSprite2:setVisible(false)
end

function EquipmentDetailMove:onClickSelect()
	if self:check2EquipEmpty() then
		-- 671756=请先选择转移装备和目标装备
		LuaController:flyHint("", "", getLang("671756"))
		return 
	end

	if not self.strenOp then
		-- 671757=转移装备不能强化
		-- 671758=目标装备不能强化
		-- 671759=转移装备的强化等级必须大于目标装备
		if not self.m_equipInfo[1]:call("getCanStrength") then
			LuaController:flyHint("", "", getLang("671757"))
			return 
		end

		if not self.m_equipInfo[2]:call("getCanStrength") then
			LuaController:flyHint("", "", getLang("671758"))
			return 
		end

		local lv1 = self.m_equipInfo[1]:call("getStrengthLevel")
		local lv2 = self.m_equipInfo[2]:call("getStrengthLevel")

		if lv2 >= lv1 then
			LuaController:flyHint("", "", getLang("671759"))
			return 
		end
	end

	self.strenOp = not self.strenOp
	self.ui.m_yesSprite:setVisible(self.strenOp)
	self:updateItem(3)
	self:updateCost()
end

function EquipmentDetailMove:onClickSelect1()
	if not isFunOpenByKey("equip_transfer_strgth") then
		LuaController:flyHint("", "", getLang("102192"))
		return
	end

	if self:check2EquipEmpty() then
		-- 671756=请先选择转移装备和目标装备
		LuaController:flyHint("", "", getLang("671756"))
		return 
	end

	if not self.holeOp then
		local _holes = self.m_equipInfo[1]:call("getHoles")
		if _holes == "" then
			-- 671760=转移装备未开孔
			LuaController:flyHint("", "", getLang("671760"))
			return
		end

		local _holes2 = self.m_equipInfo[2]:call("getHoles")
		Dprint("_holes, _holes2", _holes, _holes2)
		local holeNum1 = 0
		if _holes ~= "" then holeNum1 = #(splitString(_holes, ";")) end
		
		local holeNum2 = 0
		if _holes2 ~= "" then holeNum2 = #(splitString(_holes2, ";")) end
		Dprint("holeNum1, holeNum2", holeNum1, holeNum2)
		if holeNum2 >= holeNum1 then
			-- 671766=转移装备的孔位数量必须大于目标装备
			LuaController:flyHint("", "", getLang("671766"))
			return
		end
	end

	-- local function confirm() 
	self.holeOp = not self.holeOp
	self.ui.m_yesSprite1:setVisible(self.holeOp)
	self:updateItem(3)
	self:updateCost()
	-- end

	-- YesNoDialog:show(getLang(""), confirm)
end

function EquipmentDetailMove:onClickSelect2()
	if not isFunOpenByKey("equip_transfer_strgth") then
		LuaController:flyHint("", "", getLang("102192"))
		return
	end
	
	if self:check2EquipEmpty() then
		-- 671756=请先选择转移装备和目标装备
		LuaController:flyHint("", "", getLang("671756"))
		return 
	end

	if not self.rpOp then
		local showDias = self.m_equipInfo[1]:getProperty("showDias") 
		local diaNum = sizen(showDias)
		if diaNum <= self.m_equipInfo[1]:getProperty("extraCount") then
			-- 671761=转移装备无重铸属性
			LuaController:flyHint("", "", getLang("671761"))
			return
		end

		local equipId1 = self.m_equipInfo[1]:call("getEquipId")
		local equipId2 = self.m_equipInfo[2]:call("getEquipId")
		if equipId1 ~= equipId2 then
			-- 671762=重铸转移必须为同一种装备
			LuaController:flyHint("", "", getLang("671762"))
			return
		end
	end

	self.rpOp = not self.rpOp
	self.ui.m_yesSprite2:setVisible(self.rpOp)
	self:updateCost()
end

function EquipmentDetailMove:onTouchBegan( x,y )
	if isTouchInside(self.ui.m_btnEp3, x, y) then
		self:onClickPreview()
		return true
	end
end

function EquipmentDetailMove:onTouchMoved( x,y )
	
end

function EquipmentDetailMove:onTouchEnded( x,y )
	self.ui.m_previewNode:setVisible(false)
end

function EquipmentDetailMove:onEnter(  )
    registerScriptObserver(self, self.refreshView, "EquipmentDetailMove:refreshView")
    registerScriptObserver(self, self.updateCost, PAYMENT_COMMAND_RETURN)
end

function EquipmentDetailMove:onExit(  )
    unregisterScriptObserver(self, "EquipmentDetailMove:refreshView")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

return EquipmentDetailMove