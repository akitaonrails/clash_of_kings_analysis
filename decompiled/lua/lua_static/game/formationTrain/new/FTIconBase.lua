-- @Author: yanwei
-- @Date:   2020-01-07 17:50:18
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-12 10:34:52
--图标的基类，负责实现一些公共的功能
local ArmyTypePic={
    [1]="aormation_soldier_2.png",
    [2]="aormation_soldier_3.png",
    [3]="aormation_soldier_5.png",
    [4]="aormation_soldier_7.png",
    [5]="aormation_soldier_5.png",
    [6]="aormation_soldier_6.png",
    [7]="aormation_soldier_8.png",
    [8]="aormation_soldier_7.png",
}

local BGColor={
	[1]="BG_jinengkuang_bai.png",
    [2]="BG_jinengkuang_lv.png",
    [3]="BG_jinengkuang_lan.png",
    [4]="BG_jinengkuang_zi.png",
    [5]="BG_jinengkuang_cheng.png",
}

local NumPic = {
	[1] = 'ft_main_num1.png',
	[2] = 'ft_main_num2.png',
	[3] = 'ft_main_num3.png',
	[4] = 'ft_main_num4.png',
	[5] = 'ft_main_num5.png',
	[6] = 'ft_main_num6.png',
	[7] = 'ft_main_num7.png',
	[8] = 'ft_main_num8.png',
}

local NumLbl = {
	[1] = '137054',--I
	[2] = '137055',--II
	[3] = '137056',
	[4] = '137057',
	[5] = '137058',
	[6] = '137059',
	[7] = '137060',
	[8] = '137061',
}
local GroupName = {
	[1] = '9712276',
	[2] = '9712277',
	[3] = '9712278',
	[4] = '9712279',
	[5] = '164443',
	[6] = '164444',
	[7] = '164445',
	[8] = '164446'
}
--白绿蓝紫橙
local QualityColors = {
	cc.c3b(255, 255, 255),
	cc.c3b(132, 233, 170),
	cc.c3b(61, 164, 198),
	cc.c3b(156, 100, 174),
	cc.c3b(208, 124, 68)
}

local QualityColorsFF = {
	'FFFFFF',
	'84E9AAFF',
	'3DA4C6FF',
	'9C64AEFF',
	'D07C44FF'
}

local QualityColorsDialog = {
	'119043',-- 119043=白色
	'119044',-- 119044=绿色
	'119045',-- 119045=蓝色
	'119046',-- 119046=紫色
	'119047',-- 119047=橙色
}

local FTIconBase = class('FTIconBase')
function FTIconBase:create(  )
	local base = FTIconBase.new()
	return base
end

function FTIconBase:setNormalPros(ui, ftObj)
	-- 设置阵法基础属性
	--[[
		ui = {
			icon = icon,--阵法图标
			bg = bg,--阵法背景
			pos = pos,--阵法的罗马数字
			name = name,--阵法的名字
			name_pos = name_pos,--阵法名字+位置
			name_level = name_level,--阵法名字+等级
			lv = lv,--阵法的等级
			ftDes = ftDes,--战斗力描述
			ft = ft,--战斗力
			lock = lock,--是否锁定
			wear = wear,--是否穿戴
			bind = bind,--是否绑定
			pros = pros,--是否显示橙色属性数量
			new = new, --是否最新获得
			collect = collect, --是否收藏
		}
	]]
	local baseConfig = ftObj.baseConfig
	if ui.icon then
		local group = baseConfig.group --兵种
		self:setFTIcon(ui.icon, group)
	end
	if ui.bg then
		local quality = baseConfig.quality -- 品质
		self:setFTIconBG(ui.bg, quality)
	end
	if ui.pos then
		local position = baseConfig.position --位置
		self:setFTPos(ui.pos, position)
	end
	if ui.name then
		local group = tonumber(baseConfig.group)
		local name = getLang(GroupName[group])		
		self:setFTName(ui.name, name)
	end
	if ui.name_pos then
		local group = tonumber(baseConfig.group)
		local name = getLang(GroupName[group])
		local position = tonumber(baseConfig.position)
		local tabConts = {name, '(', getLang(NumLbl[position]), ')'}
		ui.name_pos:setString(table.concat(tabConts, ''))
	end
	if ui.name_level then
		local group = tonumber(baseConfig.group)
		local name = getLang(GroupName[group])
		local lv = ftObj.lv or 1
		local contents = {name, '(', 'Lv:', lv, ')'}
		ui.name_level:setString(table.concat( contents, '' ))
	end
	if ui.lv then
		local numLv = ftObj.lv or 1
		ui.lv:setString('Lv:'..numLv)
	end
	if ui.ftDes then
		ui.ftDes:setString(getLang('108553'))--108553=战斗力：
		if ui.ft then
			ui.ft:setPositionX(ui.ftDes:getPositionX()+ui.ftDes:getContentSize().width+2)
		end
	end
	if ui.ft then
		ui.ft:setString(ftObj.power or 0)
	end

	if ui.lock then
		self:setFTLock(ui.lock, ftObj.lock)
	end
	if ui.wear then
		self:setFTWear(ui.wear, ftObj.page)
	end
	if ui.bind then
		self:setBindState(ui.bind, ftObj.bind)
	end
	if ui.pros then
		self:setProsEffectSpr(ui.pros, ftObj)
	end
	if ui.new then
		self:setFTNew(ui.new, ftObj.new)
	end
	if ui.collect then
		self:setFTCollect(ui.collect, ftObj.collect)
	end
end

function FTIconBase:setFTNamePos(name_pos, baseConfig)
	-- name+pos
	local group = tonumber(baseConfig.group)
	local name = getLang(GroupName[group])
	local position = tonumber(baseConfig.position)
	local tabConts = {name, '(', getLang(NumLbl[position]), ')'}
	name_pos:setString(table.concat(tabConts, ''))
end

function FTIconBase:setFTCollect( icon, collect )
	-- 是否最新获得
	collect = tonumber(collect) or 0
	local pic = 'ftn_change_btn_collectSel.png'
	if collect == 0 then
		pic = 'ftn_change_btn_collectNor.png'
	end
	icon:setSpriteFrame(CCLoadSprite:loadResource(pic))
end

function FTIconBase:setFTNew( icon, isNew )
	-- 是否最新获得
	isNew = isNew or false
	icon:setVisible(isNew)
end

function FTIconBase:setFTIcon( icon, group )
	--阵法的图标
	group = tonumber(group)
	icon:setSpriteFrame(CCLoadSprite:loadResource(ArmyTypePic[group]))
end

function FTIconBase:setFTIconBG( bg, quality )
	--阵法的品质
	quality = tonumber(quality)
	bg:setSpriteFrame(CCLoadSprite:loadResource(BGColor[quality]))
end

function FTIconBase:setFTPos( sprNum, position )
	-- 设置位置的罗马数字
	position = tonumber(position)
	if sprNum.setSpriteFrame then
		sprNum:setSpriteFrame(CCLoadSprite:loadResource(NumPic[position]))
	else
		sprNum:setString(getLang(NumLbl[position]))
	end
end

function FTIconBase:setFTName( lblName, name )
	--设置阵法的名字
	lblName:setString(name)
end

function FTIconBase:setNameColor( lblName, quality )
	if lblName == nil or quality == nil then
		return
	end
	-- 设置名字颜色
	quality = math.max(atoi(quality),1)
	lblName:setColor(QualityColors[quality])
end

function FTIconBase:setFTLock( sprLock, lock )
	-- 上锁
	sprLock:setVisible(true)
	local pic = 'ftn_change_btn_unlock.png'
	lock = tonumber(lock) or 0
	if lock == 1 then
		pic = 'ftn_change_btn_lock.png'
	end
	sprLock:setSpriteFrame(CCLoadSprite:loadResource(pic))
end

function FTIconBase:setFTWear( sprWear, page )
	-- 是否穿戴
	page = tonumber(page) or 0
	sprWear:setVisible(page > 0)
end

function FTIconBase:setBindState( lblBind, bind )
	-- --是否绑定
	if bind == '1' then
		lblBind:setString(getLang('6000074'))--6000074 	已绑定
	else
		lblBind:setString(getLang('6000075'))--6000075 	未绑定
	end
end

function FTIconBase:getFTName( group )
	-- 获取名字
	group = tonumber(group)
	return GroupName[group]
end

function FTIconBase:getArbicNum( num )
	--获取阿拉伯数字
	local num = tonumber(num)
	return getLang(NumLbl[num])
end

function FTIconBase:getArbicNums(  )
	return NumLbl
end

function FTIconBase:getColorByQuality( quality )
	-- 获取品质颜色
	quality = tonumber(quality)
	return QualityColors[quality]
end
function FTIconBase:getColorFFByQuality( quality )
	quality = tonumber(quality)
	return QualityColorsFF[quality]
end

function FTIconBase:getColorsDialogByQuality( quality )
	quality = tonumber(quality)
	return QualityColorsDialog[quality]
end

function FTIconBase:setBestEffectNum(lbl, ftObj )
	-- 阵法拍卖行中设置最优属性的数目
	local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	local control = FormationTrainCtr:getInstance()
	local configModel = control:getConfigModel()
	local bestQuality, num = configModel:getBestEffectByQuality(ftObj.extraEffect)
	lbl:setString(table.concat({getLang('9310043'), 'x', num}, ''))--随机属性xN
	FTIconBase:setNameColor(lbl, bestQuality)
end

function FTIconBase:setProsEffectSpr( node, ftObj )
	if not isFunOpenByKey('formation_train_quality') then
		return
	end
	-- 显示橙色随机属性数量
	local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	local control = FormationTrainCtr:getInstance()
	local configModel = control:getConfigModel()
	local effects = configModel:parseEffectByObjEffect(ftObj.extraEffect)
	local objQuality = tonumber(ftObj.baseConfig.quality)
	if #effects<=0 or objQuality ~= 5 then
		node:setVisible(false)
	else
		node:setVisible(true)
		for i = 1, 4 do
			local child = node:getChildByTag(i)
			if child then
				local effect = effects[i]
				child:setVisible(effect~=nil)
				if effect then
					local quality = effect.effectConfig.quality or 2
					local pic = 'ft_pro_'..quality..'.png'
					child:setSpriteFrame(CCLoadSprite:loadResource(pic))
				end
			end
		end
	end
end

function FTIconBase:creatProsAndComb( ftObj, params )
	-- 创建固定属性+随机属性+套装
	local root = cc.Node:create()
	root:setAnchorPoint(cc.p(0, 0))
	local height = 0
	local ftPros = self:createFTPros(ftObj, params.pros)
	local ftComb = self:createFTComb(ftObj, params.comb)
	root:addChild(ftPros)
	root:addChild(ftComb)
	local hComb = ftComb:getContentSize().height
	local hPros = ftPros:getContentSize().height
	ftPros:setPositionY(hComb)
	root:setContentSize(cc.size(0, hComb+hPros))
	return root
end

function FTIconBase:createFTPros( ftObj,params)
	--创建基础属性
	--[[
	params:{
		include: all都包含 one固定属性 two随机属性		
		delay:label之间的间隔
		font:lable大小
		posx1:l1距离
		posx2:l2距离
		wrap:true-属性名和属性值换行 false-同行
		marquee:是否用marquee代替描述Label
		mqWith: marquee的宽度
		progress: 是否显示进度
	}
	]]
	local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	local control = FormationTrainCtr:getInstance()
	local bagModel = control:getBagModel()
	local configModel = control:getConfigModel()

	local include = params.include or 'all'
	local height = 0 --node的高度
	local temp = cc.Node:create() --元素的节点
	local delay = params.delay or 10
	local font = params.font or 20
	local posx1 = params.posx1 or 20
	local posx2 = params.posx2 or 200
	local wrap = params.wrap
	local marquee = params.marquee
	local mqWith = params.mqWith or posx2-posx1-20
	local progress = params.progress or false
	local SelfLabel = cc.Label
	if marquee then
		SelfLabel = cc.Marquee
	end
	local lineCount = 0 --当前属性的行

	local function createFixed( ... )
		--固定
		local thisEffect = ftObj.thisEffect
		local effects = configModel:parseEffectByObjEffect(thisEffect)
		for i,v in pairs(effects) do		
			local effectConfig = v.effectConfig
			local num = v.num
			local quality = configModel:getFTEffectQuality(v.effect, num)
			quality = 1 --固定属性的颜色值为白色
			local label = SelfLabel:create()
			label:setAnchorPoint(cc.p(0, 0))
			label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
			label:setString(getLang('9711928')..getLang(effectConfig.dialog))--9711928=(固定)
			self:setNameColor(label, quality)
			if marquee then
				label:setFontSize(font)
				label:setContentSize(cc.size(mqWith,30))
			else
				label:setSystemFontSize(font)
				-- label:setDimensions(posx2-posx1-20,0)
			end
			--添加文字底色
			lineCount = lineCount + 1
			if false and lineCount%2 ~= 0 then
				local sprName = wrap and "ft_filter_bg2.png" or "ft_filter_bg.png"
				local font_bg = utils.getSafeSprite(sprName,"BG_danse06.png")
				font_bg:setPositionX(posx1)
				font_bg:setOpacity(180)
				local scale_y = (label:getContentSize().height+10)/ font_bg:getContentSize().height
				font_bg:setScaleY(scale_y)
				if wrap then
					font_bg:setScaleX(320/font_bg:getContentSize().width)
				end
				font_bg:setAnchorPoint(ccp(0,0.5))
				font_bg:setPositionY(height-label:getContentSize().height/2)
				temp:addChild(font_bg)						
			end

			temp:addChild(label)
			label:setPositionX(params.posx1 or 0)
			label:setPositionY(height-label:getContentSize().height)
			if wrap then
				height = height-label:getContentSize().height-delay	
				lineCount = lineCount + 1		
			end
			label = cc.Label:create()
			label:setAnchorPoint(cc.p(0, 0))
			label:setSystemFontSize(font)
			local strValue = control:getValueByValueType(num, effectConfig.valuetype)
			label:setString('+'..strValue)
			self:setNameColor(label, quality)
			temp:addChild(label)		
			local pos_x = posx2
			local pos_y = height-label:getContentSize().height
			if wrap then
				pos_x = posx1	
			end
			label:setPosition(ccp(pos_x,pos_y))
			height = height-label:getContentSize().height-delay
		end
	end

	local function createProgress( now, max, quality, label )
		-- 创建进度条的形式
		max = max or 1
		now = tonumber(now)
		max = tonumber(max)
		local node =  cc.Node:create()
		local bg = CCLoadSprite:call("createScale9Sprite", "ft_props_bg.png")
		bg:setInsetTop(5)
	    bg:setInsetBottom(5)
	    bg:setInsetLeft(5)
	    bg:setInsetRight(5)
	    bg:setContentSize(cc.size(154, 29))
	    bg:setAnchorPoint(0, 0.5)
	    node:addChild(bg)
	    bg:setPositionY(10)
	    local path = table.concat({'ft_progress_', quality, '.png'})
	    local spr = CCLoadSprite:call("createScale9Sprite", path)
	    spr:setInsetTop(5)
	    spr:setInsetBottom(5)
	    spr:setInsetLeft(5)
	    spr:setInsetRight(5)
	    spr:setContentSize(cc.size(150, 23))
	    spr:setAnchorPoint(0, 0.5)
	    node:addChild(spr)
	    spr:setPositionY(10+1)
	    spr:setPositionX(2)
	    spr:setScaleX(now/max)
	    --设置颜色
	    local colors = {
	    	[2] = cc.c3b(156, 255, 102),
	    	[3] = cc.c3b(104, 225, 255),
	    	[4] = cc.c3b(223, 125, 255),
	    	[5] = cc.c3b(255, 220, 114),
	    }
	    quality = tonumber(quality)
	    label:setColor(colors[quality] or colors[2])
	    return node
	end
	
	local function createRandom(  )
		--附加
		local extraEffect = ftObj.extraEffect
		local effects = configModel:parseEffectByObjEffect(extraEffect)
		local maxEffect = bagModel:getMaxExtEffectByObj(ftObj)
		for i,v in pairs(effects) do
			local effectConfig = v.effectConfig
			local num = v.num
			local quality = configModel:getFTEffectQuality(v.effect, num)
			local label = SelfLabel:create()
			label:setAnchorPoint(cc.p(0, 0))
			label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
			label:setString(getLang('9711929')..getLang(effectConfig.dialog))--9711929=(随机)
			self:setNameColor(label, quality)
			if marquee then
				label:setFontSize(font)
				label:setContentSize(cc.size(mqWith,30))
			else
				label:setSystemFontSize(font)
				-- label:setDimensions(posx2-posx1-20,0)
			end
			--添加文字底色
			lineCount = lineCount + 1
			if false and lineCount%2 ~= 0 then
				local sprName = wrap and "ft_filter_bg2.png" or "ft_filter_bg.png"
				local font_bg = utils.getSafeSprite(sprName,"BG_danse06.png")
				font_bg:setOpacity(180)
				font_bg:setPositionX(posx1)
				local scale_y = (label:getContentSize().height+10) / font_bg:getContentSize().height
				font_bg:setScaleY(scale_y)
				if wrap then
					font_bg:setScaleX(320/font_bg:getContentSize().width)
				end
				font_bg:setAnchorPoint(ccp(0,0.5))
				font_bg:setPositionY(height-label:getContentSize().height/2)
				temp:addChild(font_bg)			
			end

			temp:addChild(label)
			label:setPositionX(params.posx1 or 0)
			label:setPositionY(height-label:getContentSize().height)
			if wrap then
				height = height-label:getContentSize().height-delay	
				lineCount = lineCount + 1				
			end

			label = cc.Label:create()
			label:setAnchorPoint(cc.p(0, 0))
			label:setSystemFontSize(font)
			local strValue = control:getValueByValueType(num, effectConfig.valuetype)
			local contents = {'+', strValue}
			if not maxEffect or not maxEffect[v.effect] then
				table.insert(contents, '(new)')
			elseif num>=maxEffect[v.effect] then
				-- 按策划需求删除'(max)'
				-- table.insert(contents, '(max)')
			end
			label:setString(table.concat(contents, ''))
			self:setNameColor(label, quality)
			label:setPositionY(height-label:getContentSize().height)
			local pos_x = posx2
			local pos_y = height-label:getContentSize().height
			if wrap then
				pos_x = posx1									
			end
			label:setPosition(ccp(pos_x,pos_y))
			if progress then
				local progress = createProgress(num, effectConfig.value, quality, label)
				temp:addChild(progress)
				progress:setPosition(ccp(pos_x-5, pos_y))
			end
			temp:addChild(label)

			height = height-label:getContentSize().height-delay
		end
	end
	if include == 'all' then
		createFixed()
		createRandom()
	elseif include == 'one' then
		createFixed()
	elseif include == 'two' then
		createRandom()
	end
	
	local root = cc.Node:create()
	root:setAnchorPoint(ccp(0, 0))
	root:addChild(temp)
	root:setContentSize(cc.size(0, -height))
	temp:setPositionY(-height)
	return root
end


function FTIconBase:createFTComb(ftObj, params)
	-- 创建套装属性
	--[[
	params:{
		pageData:阵法页
		delay:label之间的间隔
		font:lable大小
		posx:lable距离
		width:限制宽度
		marquee:是否用marquee代替Label
	}
	]]
	local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	local control = FormationTrainCtr:getInstance()
	local bagModel = control:getBagModel()
	local configModel = control:getConfigModel()

	local height = 0
	local temp = cc.Node:create()
	local delay = params.delay or 10
	--套装属性
	local combination = ftObj.combination
	local effectComb = {} --生效的套装属性
	local pageData = params.pageData
	if(pageData) then
		effectComb = configModel:getFTcombinationByPage(pageData)
	end
	--排序
	local sortCombination = {}
	for k,v in pairs(combination) do
		sortCombination[#sortCombination+1] = {key = k, value = v}
	end
	table.sort(sortCombination, function ( comb1, comb2 )
		--按数量排序
		return tonumber(comb1.value.num) < tonumber(comb2.value.num)
	end)
	local SelfLabel = cc.Label
	if params.marquee then
		SelfLabel = cc.Marquee
	end
	for i,c in ipairs(sortCombination) do
		local k = c.key
		local v = c.value
		local name = getLang(v.name)
		local nameNum = getLang('190002')--190002=套装加成
		local desc = configModel:getFTCombDialog(v) --描述
		local label = SelfLabel:create()
		label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
		label:setAnchorPoint(cc.p(0, 0))
		if params.marquee then
			label:setFontSize(params.font or 20)
			label:setContentSize(cc.size(params.width or 640,30))
		else
			label:setSystemFontSize(params.font or 20)
			label:setDimensions(params.width or 640,0)
		end
		local desTab = {nameNum, '(', v.num, ')', ':', desc}
		label:setString(table.concat( desTab, ''))
		label:setColor(cc.c3b(147, 147, 147))
		if effectComb[k] then
			self:setNameColor(label, v.quality)
		end
		temp:addChild(label)
		label:setPositionX(params.posx or 0)
		label:setPositionY(height-label:getContentSize().height)

		height = height-label:getContentSize().height-delay
	end
	local root = cc.Node:create()
	root:setAnchorPoint(ccp(0, 0))
	root:addChild(temp)
	root:setContentSize(cc.size(0, -height))
	temp:setPositionY(-height)
	return root
end


function FTIconBase:createFTConstPros( ftObj,params )
	--创建固定基础属性以及升级属性
	--[[
	params:{		
		delay:label之间的间隔
		font:lable大小
		posx1:l1距离
		posx2:l2距离
		posx3:l3距离
		wrap:true-属性名和属性值换行 false-同行
		width:限制宽度
		marquee:是否用marquee代替Label
	}
	]]
	local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	local control = FormationTrainCtr:getInstance()
	local bagModel = control:getBagModel()
	local configModel = control:getConfigModel()

	local height = 0
	local temp = cc.Node:create()
	local delay = params.delay or 10
	local wrap = params.wrap
	local SelfLabel = cc.Label
	local marquee = params.marquee
	local width = params.width or 200
	if marquee then
		SelfLabel = cc.Marquee
	end
	--固定
	local thisEffect = self.ftObj.thisEffect
	local nextEffect = self.ftObj.nextEffect
	local thisEffs = self.configModel:parseEffectByObjEffect(thisEffect)
	local nextEffs = self.configModel:parseEffectByObjEffect(nextEffect)
	local lineCount = 0
	for i,v in pairs(thisEffs) do		
		local effectConfig = v.effectConfig
		local num = v.num
		local quality = configModel:getFTEffectQuality(v.effect, num)
		quality = 1 --固定属性的颜色值为白色
		local label = SelfLabel:create()
		label:setAnchorPoint(cc.p(0, 0))
		label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
		if marquee then
			label:setFontSize(params.font or 20)
			label:setContentSize(cc.size(width ,30))
		else
			label:setSystemFontSize(params.font or 20)
		end
		label:setString(getLang('9711928')..getLang(effectConfig.dialog))
		self:setNameColor(label, quality)
		--添加文字底色
		lineCount = lineCount + 1
		if lineCount%2 ~= 0 then
			local sprName = wrap and "ft_filter_bg2.png" or "ft_filter_bg.png"
			local font_bg = utils.getSafeSprite(sprName,"BG_danse06.png")
			font_bg:setPositionX(params.posx1 or 20)
			font_bg:setOpacity(180)
			local scale_y = (label:getContentSize().height+10)/ font_bg:getContentSize().height
			font_bg:setScaleY(scale_y)
			if wrap then
				font_bg:setScaleX(320/font_bg:getContentSize().width)
			end
			font_bg:setAnchorPoint(ccp(0,0.5))
			font_bg:setPositionY(height-label:getContentSize().height/2)
			temp:addChild(font_bg)						
		end
		temp:addChild(label)
		label:setPositionX(params.posx1 or 0)
		label:setPositionY(height-label:getContentSize().height)
		if wrap then
			height = height-label:getContentSize().height-delay	
			lineCount = lineCount + 1		
		end

		label = cc.Label:create()
		label:setAnchorPoint(cc.p(0, 0))
		label:setSystemFontSize(params.font or 20)
		local strValue = control:getValueByValueType(num, effectConfig.valuetype)
		label:setString(strValue)
		self:setNameColor(label, quality)
		temp:addChild(label)		
		local pos_x = params.posx2 or 235
		local pos_y = height-label:getContentSize().height
		if wrap then
			pos_x = params.posx1 or 0	
		end
		label:setPosition(ccp(pos_x,pos_y))

		label = cc.Label:create()
		label:setAnchorPoint(cc.p(0, 0))
		label:setSystemFontSize(params.font or 20)
		local nextStr = ''
		if not table.isNilOrEmpty(nextEffs) and nextEffs[i] ~= '' then
			strValue = control:getValueByValueType(nextEffs[i].num-thisEffs[i].num, effectConfig.valuetype)
			nextStr = table.concat({'+', strValue}, '')
		else
			nextStr = 'max'
		end
		label:setString(nextStr)
		self:setNameColor(label, quality)
		temp:addChild(label)		
		local pos_x_next = params.posx3 or 430
		local pos_y_next = height-label:getContentSize().height
		if wrap then
			pos_x_next = params.posx2 or 235	
		end
		label:setPosition(ccp(pos_x_next,pos_y_next))

		height = height-label:getContentSize().height-delay
	end
	local root = cc.Node:create()
	root:setAnchorPoint(ccp(0, 0))
	root:addChild(temp)
	root:setContentSize(cc.size(0, -height))
	temp:setPositionY(-height)
	return root
end

return FTIconBase