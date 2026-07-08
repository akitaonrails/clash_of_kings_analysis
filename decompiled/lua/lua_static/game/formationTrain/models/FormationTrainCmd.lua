-- @Author: yanwei
-- @Date:   2020-01-17 11:08:57
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-09-16 16:17:42
--阵法相关的消息
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTCommandBase = Drequire('game.formationTrain.models.BaseCommand')
local FormationTrainCmd = class('FormationTrainCmd')
function FormationTrainCmd:create(  )
	local cmdManager = FormationTrainCmd.new()
	cmdManager:init()
	return cmdManager
end

function FormationTrainCmd:init(  )
	
end

--[[
FTobj
阵法球obj	（下面所有FTobj都是指这个格式）.
	uuid(String)	唯一ID
	uid(String)		玩家id
	basicId(String)	基础属性（样式、名字、位置等等）配置id（formation_train_basic表）
	page(int)		在哪页阵法页上（0表示没镶嵌）
	extraEffect(String)	随机属性
	lock(int)		0没锁 1上锁
	lv(int)			等级
	thisEffect(String)	本级固定属性
	nextEffect(String)	下一级固定属性（如果是最高级发空串）
	disassemble(String)	分解的rewardId
	power(int)			战斗力
	lvUpItems(String)	升级所需道具和数量 itemId;num|itemId;num|itemId;num
	cannotMerge(0/1) 是否能合成1不能合成
	bind bool类型true代表绑定
	作用号格式	1011_1012;10|1013;5
]]

--[[
formationTrain.bag		背包信息（这个应该登录会要，所以一些基础信息希望放在这里）
	参数 无
	返回
	info(array，全是FTobj)
	freeTimes(int)		当天剩余刷新次数
	updateTime(long)	上次抽卡重置时间
	pageCount(int)		阵法页数量
	merge(obj)
		first(String)	主体阵法球的uuid
		second(String)	次要阵法球的uuid
		third(String)	合成出的basicId
		thirdEffect(String)	合成那个阵法球的固定属性
		newEffect(String)	合成那个阵法球的随机属性
	pageData(array) 里面obj
	    num(int)    顺序id
	    name(String)  名字，没起名字是空字符串
	    state(int)    状态  0空闲 1出征
	    defence(int)  状态  0空闲 1防守
	    marchUuid(String)  出征状态下行军uuid
	autoBreak(String)	1;1;2;3|2;2|3;3		
						自动分解目前设置。竖线分隔group，后面是品质
]]
local FormationTrainBagCmd = class('FormationTrainBagCmd', FTCommandBase)
function FormationTrainBagCmd.create(  )
	local cmd = FormationTrainBagCmd.new()
	cmd:initWithName("formationTrain.bag")
	cmd:send() 
end

function FormationTrainBagCmd:dealData( tbl )
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
    bagModel:parse(tbl)

    gNotifierCenter:trigger(Events.FormationTrainBag, bagModel)
end

--[[
formationTrain.mount	镶嵌
	参数
	page(int)		符文页
	uuid(String)	要镶嵌的阵法球唯一ID
	返回
	balls(array)	因为这次镶嵌可能改变的阵法球数据（镶嵌的那个，和可能被顶替下来那个，都是FTobj改变的数据）
	（失败返回错误码）
]]
local FormationTrainMountCmd = class('FormationTrainMountCmd', FTCommandBase)
function FormationTrainMountCmd.create( uuid, page )
	local cmd = FormationTrainMountCmd.new()
	cmd:initWithName("formationTrain.mount")
	cmd:putParam('uuid', CCString:create(uuid))
	page = atoi(page)
	cmd:putParam("page", CCInteger:create(page))
	cmd:send() 
end

function FormationTrainMountCmd:dealData( tbl )
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
    bagModel:changeFTObjs(tbl.balls or {})

    gNotifierCenter:trigger(Events.FormationTrainChange)
end

--[[
formationTrain.dismount	卸下
	参数
	uuid(String)	希望卸下的阵法球唯一ID
	返回
	balls(array)	因为这次镶嵌可能改变的阵法球数据（镶嵌的那个，和可能被顶替下来那个，都是FTobj改变的数据）
	（失败返回错误码）
]]
local FormationTrainDismountCmd = class('FormationTrainDismountCmd', FTCommandBase)
function FormationTrainDismountCmd.create( uuid )
	local cmd = FormationTrainDismountCmd.new()
	cmd:initWithName("formationTrain.dismount")
	cmd:putParam('uuid', CCString:create(uuid))
	cmd:send() 
end

function FormationTrainDismountCmd:dealData( tbl )
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
    bagModel:changeFTObjs(tbl.balls or {})

    gNotifierCenter:trigger(Events.FormationTrainChange, nil, -1)
end

--[[
formationTrain.upgrade	升级
	参数
	uuid(String)	阵法球唯一id
	返回
	ball(FTobj)		升级后阵法球obj
	（失败返回错误码，道具数量通过道具推送更新）
]]
local FormationTrainUpgradeCmd = class('FormationTrainUpgrageCmd', FTCommandBase)
function FormationTrainUpgradeCmd.create( uuid )
	local cmd = FormationTrainUpgradeCmd.new()
	cmd:initWithName("formationTrain.upgrade")
	cmd:putParam('uuid', CCString:create(uuid))
	cmd:send() 
end

function FormationTrainUpgradeCmd:dealData( tbl )
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
    bagModel:changeFTObjs({tbl.ball})

    gNotifierCenter:trigger(Events.FormationTrainUpgrage, tbl.ball)
end


--[[
formationTrain.merge  发起继承
  参数
  first(String)  主体阵法球的uuid
  second(String)  次要阵法球的uuid
  返回
  first(String)  主体阵法球的uuid
  second(String)  次要阵法球的uuid
  third(String)  合成出的basicId
  thirdEffect(String)  合成那个阵法球的固定属性
  newEffect(String)  合成那个阵法球的随机属性
  cPower(int) 合成的那个阵法球的战斗力
]]
local FormationTrainMergeCmd = class('FormationTrainMergeCmd', FTCommandBase)
function FormationTrainMergeCmd.create( first,second )
	local cmd = FormationTrainMergeCmd.new()
	cmd:initWithName("formationTrain.merge")
	cmd:putParam('first', CCString:create(first))
	cmd:putParam('second', CCString:create(second))
	cmd:send() 
end

function FormationTrainMergeCmd:dealData( tbl )
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
	bagModel:setLastMerge(tbl)
    gNotifierCenter:trigger(Events.FormationTrainMerge, tbl)
end

--[[
formationTrain.choose	选择继承
	参数
	choose(int)		1、2、3分别表示选择了主体、次要和新的
	返回
	ball(FTobj)		最后留下来的那个
]]
local FormationTrainChooseCmd = class('FormationTrainChooseCmd', FTCommandBase)
function FormationTrainChooseCmd.create( choose )
	local cmd = FormationTrainChooseCmd.new()
	cmd:initWithName("formationTrain.choose")
	cmd:putParam('choose', CCInteger:create(choose))
	cmd:send() 
end

function FormationTrainChooseCmd:dealData( tbl )
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
	bagModel:setLastMerge(nil)
    gNotifierCenter:trigger(Events.FormationTrainChoose, tbl)
end

--[[
formationTrain.changeName  阵法页改名
  参数
  page(int)
  name(String)
  返回
  page(int)
  name(String)
]]
local FormationTrainChangeNameCmd = class('FormationTrainChangeNameCmd', FTCommandBase)
function FormationTrainChangeNameCmd.create( page, name )
	local cmd = FormationTrainChangeNameCmd.new()
	cmd:initWithName("formationTrain.changeName")
	cmd:putParam('page', CCInteger:create(page))
	cmd:putParam('name', CCString:create(name))
	cmd:send()
end
function FormationTrainChangeNameCmd:dealData( tbl )
	-- body
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
    bagModel:changePageName(tbl.page, tbl.name)
    gNotifierCenter:trigger(Events.FormationTrainChangeName, tbl)
end

--[[
formationTrain.newPage  解锁新阵法页
	  无参数
	  返回
	  num(int)    顺序id
]]
local FormationTrainNewPageCmd = class('FormationTrainNewPageCmd', FTCommandBase)
function FormationTrainNewPageCmd.create( ... )
	-- body
	local cmd = FormationTrainNewPageCmd.new()
	cmd:initWithName("formationTrain.newPage")
	cmd:send()
end
function FormationTrainNewPageCmd:dealData( tbl )
	-- body
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
	local num = tonumber(tbl.num)
    bagModel:newPage(num)
    gNotifierCenter:trigger(Events.FormationTrainNewPage, num)
end

--[[
formationTrain.break	分解
	参数
	uuid(String)	阵法球唯一ID
	返回
	goods(array)	增加的道具（格式是用reward发奖返回的格式）
	（失败返回错误码）
]]
local FormationTrainBreakCmd = class('FormationTrainBreakCmd', FTCommandBase)
function FormationTrainBreakCmd.create( uuid )
	local cmd = FormationTrainBreakCmd.new()
	cmd:initWithName("formationTrain.break")
	cmd:putParam('uuid', CCString:create(uuid))
	cmd.ftObjUUId = uuid
	cmd:send()
end
function FormationTrainBreakCmd:dealData( tbl )
	-- body
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
    bagModel:breakFTObj(self.ftObjUUId)
    bagModel:addRewards(tbl.goods)
    gNotifierCenter:trigger(Events.FormationTrainBreak, tbl.goods, self.ftObjUUId)
end

--[[
formationTrain.breakBatch  批量分解
  参数
  uuids(String)  分号分隔，要分解的uuid
  返回
  success(String)  分号分隔，成功的uuid
  fail(String)  分号分隔，失败的uuid
  goods(array)  增加的道具（格式是用reward发奖返回的格式）
]]
local FormationTrainBreakBatchCmd = class('FormationTrainBreakBatchCmd', FTCommandBase)
function FormationTrainBreakBatchCmd.create( uuids )
	local cmd = FormationTrainBreakBatchCmd.new()
	cmd:initWithName("formationTrain.breakBatch")
	cmd:putParam('uuids', CCString:create(uuids))
	cmd:send()
end
function FormationTrainBreakBatchCmd:dealData( tbl )
	-- body
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
    bagModel:breakBatchFTObjs(tbl.success)
    bagModel:addRewards(tbl.goods)
    gNotifierCenter:trigger(Events.FormationTrainBreakBatch, tbl.goods, tbl.success)
end
--[[
formationTrain.lockBatch  批量锁定
  参数
  uuids(String)  分号分隔，要锁定的uuid
  返回
  success(String)  分号分隔，成功的uuid
  fail(String)  分号分隔，失败的uuid
]]
local FormationTrainLockBatchCmd = class('FormationTrainLockBatchCmd', FTCommandBase)
function FormationTrainLockBatchCmd.create( uuids )
	local cmd = FormationTrainLockBatchCmd.new()
	cmd:initWithName("formationTrain.lockBatch")
	cmd:putParam('uuids', CCString:create(uuids))
	cmd:send()
end
function FormationTrainLockBatchCmd:dealData( tbl )
	-- body
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
    bagModel:lockBatchFTObj(tbl.success)
    gNotifierCenter:trigger(Events.FormationTrainLockBatch, tbl.success)
end
--[[
formationTrain.lock    上锁解锁
  参数
  uuid(String)
  lock(boolean)  true上锁false解锁
  返回
  uuid(String)  发来的uuid
  state(boolean)  现在状态，1上锁0解锁
]]
local FormationTrainLockCmd = class('FormationTrainLockCmd', FTCommandBase)
function FormationTrainLockCmd.create( uuid,lock )
	local state = false
	lock = tonumber(lock)
	if lock == 1 then
		state = true
	end
	local cmd = FormationTrainLockCmd.new()
	cmd:initWithName("formationTrain.lock")
	cmd:putParam('uuid', CCString:create(uuid))
	cmd:putParam('lock', CCBool:create(state))
	cmd:send()
end
function FormationTrainLockCmd:dealData( tbl )
	-- body
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
	local lock = tbl.state
    bagModel:lockFTObj(tbl.uuid, lock)
    gNotifierCenter:trigger(Events.FormationTrainLock, tbl.uuid)

    lock = tonumber(lock)
    if lock == 1 then
    	--9711895=已锁定
    	-- LuaController:flyHint("", "", getLang('9711895'))
    else
    	--9711894=未锁定
    	-- LuaController:flyHint("", "", getLang('9711894'))
    end
end

--[[
formationTrain.collect    收藏
  参数
  uuid(String)
  collect(boolean)  true收藏false取消收藏
  返回
  uuid(String)  发来的uuid
  collect(boolean)  现在状态，1收藏0取消收藏
]]
local FormationTrainCollectCmd = class('FormationTrainCollectCmd', FTCommandBase)
function FormationTrainCollectCmd.create( uuid, collect )
	local state = false
	collect = tonumber(collect)
	if collect == 1 then
		state = true
	end
	local cmd = FormationTrainCollectCmd.new()
	cmd:initWithName("formationTrain.collect")
	cmd:putParam('uuid', CCString:create(uuid))
	cmd:putParam('collect', CCBool:create(state))
	cmd:send()
end
function FormationTrainCollectCmd:dealData( tbl )
	-- body
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
	local collect = tbl.collect
    bagModel:collectFTObj(tbl.uuid, collect)
    gNotifierCenter:trigger(Events.FormationTrainCollect, tbl.uuid)
end

--[[
formationTrain.draw		抽卡
	参数
	times(int)		抽卡次数
	activityId(String)
	drawId(int)
	isAuto(bool)	自动使用全部剩余次数
    这俩就是pool消息里的参数，表示抽哪个卡池。
    两个参数为了验证，防止时间过了玩家想抽的和真实抽的不是同一个卡池。

	返回
	balls(array)	获得的新的阵法球obj
	freeTimes(int)		当天剩余刷新次数
	updateTime(long)	上次抽卡重置时间
	（道具数量通过道具推送更新）

	消息更改
	balls里被分解的会是这样的obj
		autoBreak(int)	1，用来表示被分解了，没被分解的没有这个字段
		basicId(String)	基础属性（样式、名字、位置等等）配置id（formation_train_basic表）
		extraEffect(String)	随机属性
		goods(array)	分解成什么道具了，
	breakGoods(array)  自动分解给的道具，汇总,这个和分解返回那个格式一样
	score(int)	阵法抽取积分
	freeScore(int)    免费抽取的换取积分

	又该
	activityId(String)
    freeTimes(int)    当天剩余免费次数（卡池没有免费不传）
    updateTime(long)  抽卡免费次数刷新时间（卡池没有免费不传
]]
local FormationTrainDrawCmd = class('FormationTrainDrawCmd', FTCommandBase)
function FormationTrainDrawCmd.create( times, activityId, drawId, isAuto )
	local cmd = FormationTrainDrawCmd.new()
	cmd:initWithName("formationTrain.draw")
	cmd:putParam('times', CCInteger:create(times))
	cmd:putParam('activityId', CCString:create(activityId))
	cmd:putParam('drawId', CCInteger:create(tonumber(drawId)))
	if isAuto then
        cmd:putParam("isAuto", CCBool:create(isAuto))
	end
	cmd:send()
end
function FormationTrainDrawCmd:dealData( tbl )
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
	bagModel:drawFTObj(tbl)
	if tbl.infoDic.isAuto then
		local view = Drequire('game.formationTrain.luck.FTLuckDrawRewardView'):create(tbl.balls, nil, nil, true)
		PopupViewController:addPopupView(view)
	else
		gNotifierCenter:trigger(Events.FormationTrainDraw, tbl)
	end
end

--[[
formationTrain.defence	设置守军阵法页
	参数
	page(int)
	putOn(boolean)  true设置 false卸下
	返回
	defence(int)	设置后守军阵法页，0代表没有阵法页
	（失败返回错误码）
]]
local FormationTrainDefenceCmd = class('FormationTrainDefenceCmd', FTCommandBase)
function FormationTrainDefenceCmd.create( page, putOn )
	local cmd = FormationTrainDefenceCmd.new()
	cmd:initWithName("formationTrain.defence")
	cmd:putParam('page', CCInteger:create(page))
	cmd:putParam('putOn', CCBool:create(putOn))
	cmd:send()
end
function FormationTrainDefenceCmd:dealData( tbl )
	-- body
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
	local defence = tonumber(tbl.defence)
    bagModel:setPageDefence(defence)
    gNotifierCenter:trigger(Events.FormationTrainDefence, defence)
end

--[[
formationTrain.reset  重置
  参数
  uuid(String)
  返回
  ball(FTobj)    重置后阵法球obj
  goods(obj)  返回的
    key是道具id，value是道具数量
]]
local FormationTrainResetCmd = class('FormationTrainResetCmd', FTCommandBase)
function FormationTrainResetCmd.create( uuid )
	local cmd = FormationTrainResetCmd.new()
	cmd:initWithName("formationTrain.reset")
	cmd:putParam('uuid', CCString:create(uuid))
	cmd:send()
end
function FormationTrainResetCmd:dealData( tbl )
	-- body
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
    bagModel:changeFTObjs({tbl.ball})
    gNotifierCenter:trigger(Events.FormationTrainReset, tbl.goods, tbl.ball)
end

--[[
formationTrain.autoBreak	设置自动分解
	传入参数
	choose(String)		1;1;2;3|2;2|3;3	设置成啥样的（全量），没选的兵种可以不用带上，
	返回参数
	choose(String)		1;1;2;3|2;2|3;3	原样返回，失败了会返回错误码
]]

local FormationTrainAutoBreakCmd = class('FormationTrainAutoBreakCmd', FTCommandBase)
function FormationTrainAutoBreakCmd.create( choose )
	local cmd = FormationTrainAutoBreakCmd.new()
	cmd:initWithName('formationTrain.autoBreak')
	cmd:putParam('choose', CCString:create(choose))
	cmd:send()
end

function FormationTrainAutoBreakCmd:dealData( tbl )
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
    bagModel:dealAutoBreak(tbl.choose)
    gNotifierCenter:trigger(Events.FormationTrainAutoBreak, tbl)
end

--[[
formationTrain.exchange		积分兑换
	type(int)  0-付费 1-免费 没有这个参数认为为付费的
	返回
	ball(新的阵法球，阵法球格式)
	score(int)	阵法抽取积分
	
	freeScore(int)    免费抽取的换取积分
  	ballList(array)  里面都是阵法球的格式
]]

local FormationTrainExchangeCmd = class('FormationTrainExchangeCmd', FTCommandBase)
function FormationTrainExchangeCmd.create( tpe )
	tpe = tonumber(tpe) or 0
	local cmd = FormationTrainExchangeCmd.new()
	cmd:initWithName('formationTrain.exchange')
	cmd:putParam('type', CCInteger:create(tpe))
	cmd:send()
end

function FormationTrainExchangeCmd:dealData( tbl )
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
    bagModel:dealExchange(tbl)
    gNotifierCenter:trigger(Events.FormationTrainExchange, tbl)
end

--[[
formationTrain.pool  卡池内容
  返回参数
  pool(array)
    activityId(String)    卡池id
    drawId(int)    另外一个index，等抽卡的时候要返回来

    endTime(long)    卡池结束时间（有这个字段就是限时卡池，没有就是常驻）
    remain(int)    剩余抽卡次数
    total(int)    总共抽卡次数
    goodsId(String)  抽卡道具id
    priority(int)  显示优先级，越小越靠左
    score(int)      一抽算几个兑换的积分(0不要)
    
    freeTimes(int)    当天剩余免费次数（卡池没有免费不传）
    updateTime(long)  抽卡免费次数刷新时间（卡池没有免费不传）
]]
local FormationTrainPoolCmd = class('FormationTrainPoolCmd', FTCommandBase)
function FormationTrainPoolCmd.create(  )
	local cmd = FormationTrainPoolCmd.new()
	cmd:initWithName('formationTrain.pool')
	cmd:send()
end

function FormationTrainPoolCmd:dealData(tbl)
	--test yanwei
	--[[
	local tbl = {
		pool = {
			{
				activityId = '42730000',
				drawId = '0',
				goodsId = '209699',
				priority = '0',
				score = '1',
				freeTimes = '3',
				updateTime = '1595853744000'
			},
			{
				activityId = '42730001',
				drawId = '1',
				goodsId = '209700',
				priority = '1',
				score = '0',
				remain = '50',
				total = '100',
				endTime = '1595853744000'
			}
		}
	}
	]]
	local bagModel = FormationTrainCtr:getInstance():getBagModel()
	bagModel:dealPool(tbl)
	gNotifierCenter:trigger(Events.FormationTrainPool)
end

-------------推送---------------

--[[
push.formation.train.add
  balls(array) 里面阵法球格式
  show(bool)  谈不谈界面
]]
function FormationTrainCmd:pushFormationTrainAdd( tbl )
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
    bagModel:dealPushAdd(tbl)

    local show = tbl.show
    if show == '1' then
  --   	local FTLuckDrawRewardView = Drequire('game.formationTrain.luck.FTLuckDrawRewardView')
		-- local view = FTLuckDrawRewardView:create(tbl.balls, nil, true)
		local FTChestUseView = Drequire('game.formationTrain.common.FTChestUseView')
		local view = FTChestUseView:create(tbl.balls, 1)
		PopupViewController:addPopupView(view)
    end
end
---------------------请求数据--------------------------

function FormationTrainCmd:reqFormationTrainBag(  )
	--背包信息
	local pageBag = isFunOpenByKey('formation_train_page')--新版阵法分页去数据开关
	if pageBag then
		self:reqFormationTrainBagNew()
	else
		FormationTrainBagCmd.create()
	end
end

function FormationTrainCmd:reqFormationTrainBagNew()
	local page = 1
	local data = nil
	local function reqBag()
		local params = {
			{"pageNo",CCInteger:create(page)}
		}
		utils.requestServer('formationTrain.bag', params, nil, function ( tbl )
			local totalPage = tonumber(tbl.totalPage or 1)
			if page == 1 then
				data = tbl
			else
				local info = tbl.info or {}
				for i,v in ipairs(info) do
					table.insert(data.info, v)
				end
			end
			if page<totalPage then
				page = page+1
				reqBag()
			else
				local bagModel = FormationTrainCtr.getInstance():getBagModel()
				bagModel:parse(data)
				gNotifierCenter:trigger(Events.FormationTrainBag, bagModel)
			end
		end )
	end
	reqBag()
end

function FormationTrainCmd:reqFormationTrainMount( uuid, page )
	-- 镶嵌
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
	local pageState = bagModel:getPageStateByIdx(page)
	if pageState == 1 then
		--9700221=该阵法正在使用中
		LuaController:flyHint("", "", getLang('9700221'))
		return
	end
	local bindState = bagModel:getBindState(uuid)
	if bindState == 0 then
		--6000076 	装备到身上将会绑定该阵法，将无法进行交易，是否确定装备？
		local dialog = YesNoDialog:call("showYesDialog", getLang('6000076'),false,cc.CallFunc:create(function() 
			local cmd = FormationTrainMountCmd.create(uuid, page)
		end ), false)
	else
		local cmd = FormationTrainMountCmd.create(uuid, page)
	end
end

function FormationTrainCmd:reqFormationTrainDismount( uuid )
	-- 卸下
	local cmd = FormationTrainDismountCmd.create(uuid)
end

function FormationTrainCmd:reqFormationTrainUpgrade( uuid )
	-- 升级
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
	local bindState = bagModel:getBindState(uuid)
	if bindState == 0 then
		--6000077 	升级装备将会绑定该阵法，将无法进行交易，是否确定升级？
		local dialog = YesNoDialog:call("showYesDialog", getLang('6000077'),false,cc.CallFunc:create(function() 
			local cmd = FormationTrainUpgradeCmd.create(uuid)
		end ), false)
	else
		local cmd = FormationTrainUpgradeCmd.create(uuid)
	end
end

function FormationTrainCmd:reqFormationTrainMerge( first, second )
	-- 发起继承
	local cmd = FormationTrainMergeCmd.create(first, second)
end

function FormationTrainCmd:reqFormationTrainChoose( choose )
	-- 选择继承
	local cmd = FormationTrainChooseCmd.create(choose)
end

function FormationTrainCmd:reqFormationTrainChangeName( page, name )
	-- 修改阵法页的名字
	local cmd = FormationTrainChangeNameCmd.create(page, name)
end

function FormationTrainCmd:reqFormationTrainNewPage(  )
	-- 解锁新的阵法页
	local cmd = FormationTrainNewPageCmd.create()
end

function FormationTrainCmd:reqFormationTrainBreak( uuid )
	-- 分解
	--分解前判断
	local bagModel = FormationTrainCtr.getInstance():getBagModel()
	local ftObj = bagModel:getFtObjByUUID(uuid)
	local page = tonumber(ftObj.page)
	local lock = tonumber(ftObj.lock)
	if page>0 then
		--9711860=阵法使用中,无法分解
		LuaController:flyHint("", "", getLang('9711860'))
		return
	elseif lock == 1 then
		--9711861=此阵法已经装配，无法分解
		LuaController:flyHint("", "", getLang('9711861'))
		return
	end 

	local cmd = FormationTrainBreakCmd.create(uuid)
end

function FormationTrainCmd:reqFormationTrainBreakBatch( uuids )
	-- 批量分解
	local configModel = FormationTrainCtr:getInstance():getConfigModel()
	local maxNum = tonumber(configModel:getDataConfigByKey('k1')) or 500
	local _uuids = string.split(uuids, ';')
	if #_uuids>maxNum then
		self:reqFormationTrainBreakBatchNew(_uuids, maxNum)
	else
		local cmd = FormationTrainBreakBatchCmd.create(uuids)
	end
end

function FormationTrainCmd:reqFormationTrainBreakBatchNew(uuids, maxNum)
	-- 优化版批量分解
	local maxLen = #uuids
	local oneMax = maxNum
	local goods = {}
	local function dealEnd()
		-- 请求完成
		GameController:call("getInstance"):call("removeWaitInterface")
		gNotifierCenter:trigger(Events.FormationTrainBreakBatch, goods, {})
	end
	local function reqBreakBatch(_from)
		if _from>maxLen then
			dealEnd()
			return
		end
		local _end = math.min(maxLen, _from+oneMax-1)
		local _uuids = {}
		for i = _from, _end do
			table.insert(_uuids, uuids[i])
		end
		_uuids = table.concat(_uuids, ';')
		local params = {
			{"uuids",CCString:create(_uuids)}
		}
		utils.requestServer('formationTrain.breakBatch', params, nil, function ( tbl )
			local bagModel = FormationTrainCtr.getInstance():getBagModel()
			bagModel:breakBatchFTObjs(tbl.success)
			bagModel:addRewards(tbl.goods)
			for i,v in ipairs(tbl.goods) do
				table.insert(goods, v)
			end
			reqBreakBatch(_end+1)
		end )
	end
	GameController:call("getInstance"):call("showWaitInterface")
	reqBreakBatch(1)
end

function FormationTrainCmd:reqFormationTrainLockBatch( uuids )
	-- 批量锁定
	local cmd = FormationTrainLockBatchCmd.create(uuids)
end

function FormationTrainCmd:reqFormationTrainLock( uuid,lock )
	-- 解锁、锁定 lock 1为上锁
	local cmd = FormationTrainLockCmd.create(uuid, lock)
end

function FormationTrainCmd:reqFormationTrainCollect( uuid, state )
	-- 收藏 state 1收藏
	local cmd = FormationTrainCollectCmd.create(uuid, state)
end

function FormationTrainCmd:reqFormationTrainDraw( times, activityId, drawId, isAuto )
	-- 抽卡
	FormationTrainDrawCmd.create(times, activityId, drawId, isAuto)
end

function FormationTrainCmd:reqFormationTrainDefence( page, putOn )
	-- 设置守军阵法页
	local cmd = FormationTrainDefenceCmd.create(page, putOn)
end

function FormationTrainCmd:reqFormationTrainReset( uuid )
	-- 重置后阵法
	local cmd = FormationTrainResetCmd.create(uuid)
end

function FormationTrainCmd:reqFormationTrainAutoBreak( choose )
	-- 自动分解
	FormationTrainAutoBreakCmd.create(choose)
end

function FormationTrainCmd:reqFormationTrainExchange( tpe )
	-- 积分抽卡
	FormationTrainExchangeCmd.create(tpe)
end

function FormationTrainCmd:reqFormationTrainPool(  )
	-- 抽卡奖池
	FormationTrainPoolCmd.create()
end

return FormationTrainCmd