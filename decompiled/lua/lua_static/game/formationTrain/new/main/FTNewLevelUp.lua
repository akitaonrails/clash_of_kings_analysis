-- @Author: yanwei
-- @Date: 2020-11-30 18:41:39
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-11-30 18:41:39
-- 阵法升级
local FTNewLevelUp = class('FTNewLevelUp', PopupBaseView)
local FTIconBase = Drequire('game.formationTrain.new.FTIconBase')
function FTNewLevelUp:create(ftObj)
    local view = FTNewLevelUp.new()
    Drequire("game.formationTrain.new.main.FTNewLevelUp_ui"):create(view, 0, contenSize)
	if view:initView(ftObj) then
		return view
	end
end

function FTNewLevelUp:initView(ftObj)
    local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
    self.control = FormationTrainCtr:getInstance()
	self.configModel = self.control:getConfigModel()
    self.bagModel = self.control:getBagModel()
    self.ftObj = ftObj
    self.items = {} --道具
    self.m_isLevelUp = false
    self.pageState = self.bagModel:getPageStateByIdx(ftObj.page)
    self.m_tableView = self:createTableView(self.ui.m_listNode)
    self:refreshView(false)
    return true
end

function FTNewLevelUp:createTableView( parent, direction )
	local tableView = cc.TableView:create(parent:getContentSize())
	tableView:setDirection(direction or cc.SCROLLVIEW_DIRECTION_VERTICAL)
	tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	tableView:setDelegate()
	tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	parent:addChild(tableView)
	return tableView
end

function FTNewLevelUp:refreshView(isLevel)
    FTIconBase:setNormalPros({icon = self.ui.m_icon, 
					bg = self.ui.m_kuang_bg, 
					name_pos = self.ui.m_name, 
                    lv = self.ui.m_nowLevel,
                    ft = self.ui.m_fight,
                    ftDes = self.ui.m_fightDes}, self.ftObj)
                    
    self.m_levelData = self.bagModel:getLevelEffects(self.ftObj)
    self.m_tableView:reloadData()

    self:updateTool(isLevel)
end

function FTNewLevelUp:cellSizeForTable(tab, idx)
    return 540, 30
end

function FTNewLevelUp:numberOfCellsInTableView(tab, idx)
    -- body
    return #self.m_levelData 
end

function FTNewLevelUp:tableCellAtIndex(tab, idx)
    -- body
    local cell = tab:dequeueCell()
    if not cell then
        local FTNewChangeCell = Drequire('game.formationTrain.new.main.FTNewLevelUpProsCell')
        cell = FTNewChangeCell:create()
    end
    cell:refreshCell(self.m_levelData[idx+1], idx)
    return cell
end

function FTNewLevelUp:checkPageState(  )
	-- 检查阵法页的状态
	if self.pageState == 1 then
		--9700221=该阵法正在使用中
		LuaController:flyHint("", "", getLang('9700221'))
		return false
	end
	return true
end

function FTNewLevelUp:updateTool( isLevel )
	--材料
	local idx = 1
	for i = 1,2 do
		self.ui['m_nodeNeed'..i]:setVisible(false)
	end
	self.items = self.configModel:parselvUpItems(self.ftObj.lvUpItems)
	for i,v in ipairs(self.items) do
		local node = self.ui['m_nodeNeed'..i]
		if not node then
			break
		end
		node:setVisible(true)
		local itemId = tonumber(v.item)
		local needNum = v.num
		local tinfo = ToolController:call("getToolInfoByIdForLua", itemId)
        if tinfo then
            local iconName = tinfo:getProperty("icon")..".png"
            local currentNum = tinfo:call("getCNT")
            local name = tinfo:call("getName")
            local pic = CCLoadSprite:createSprite(iconName)
            local isEnough = false
	        if currentNum >= needNum then
	            isEnough = true
	        end
	        self.ui['m_name'..idx]:setString(name)
	        self.ui['m_num'..idx]:setString(table.concat({currentNum, '/', needNum}, ''))
	        CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 50, true) 
        	self.ui['m_sprNode'..idx]:addChild(pic)
        	if isEnough then
		        self.ui['m_OKSpr'..idx]:setVisible(true)
		        self.ui['m_NOSpr'..idx]:setVisible(false)
		        self.ui['m_num'..idx]:setColor(cc.c3b(4,150,8))        
		    else
		        self.ui['m_NOSpr'..idx]:setVisible(true)
		        self.ui['m_OKSpr'..idx]:setVisible(false)
		        self.ui['m_num'..idx]:setColor(cc.c3b(255,237,220))
		    end

		    if isLevel then
		    	self:showParticle(self.ui['m_particleNode'..idx])
		    end
        end
		idx = idx+1
	end
end

function FTNewLevelUp:showParticle(node)
    local params = {}
    params.parNode = node
    params.isClearBeforeAdd = true
    params.tblParticles = {"sp_Extraction_4"}
    params.tblPositions= {cc.p(0,0)}
    createParticles(params)
end

function FTNewLevelUp:checkLevelEnough(  )
	-- 判断升级材料是否足够
	for i,v in ipairs(self.items) do
		local itemId = tonumber(v.item)
		local needNum = v.num
		local tinfo = ToolController:call("getToolInfoByIdForLua", itemId)
        if tinfo then
            local currentNum = tinfo:call("getCNT")
	        if currentNum < needNum then
	            return false
	        end
        end
	end
	return true
end

function FTNewLevelUp:onClickClose()
    self:call("closeSelf")
end

function FTNewLevelUp:onClickGet1(  )
	--升级需要的材料1
	local info = self.items[1]
	if info then
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(info.item)
		if view then
			PopupViewController:call("addPopupView", view)
	    end
	end
end

function FTNewLevelUp:onClickGet2(  )
	--升级需要的材料2
	local info = self.items[2]
	if info then
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(info.item)
		if view then
			PopupViewController:call("addPopupView", view)
	    end
	end
end

function FTNewLevelUp:onClickLevelUp(  )
	--升级
	if not self:checkPageState() then
		return
	end
	--到达最大等级
	if  string.isNilOrEmpty(self.ftObj.nextEffect) then
		CCCommonUtilsForLua:call("flyHint", "", "", _lang("169843"))--169843=已达最大等级
		return
	end
	--判断材料
	if not self:checkLevelEnough() then
		LuaController:flyHint("", "", getLang('102198'))-- 102198=道具不足
		return
	end

	local cmdManager = self.control:getCmdManager()
	cmdManager:reqFormationTrainUpgrade(self.ftObj.uuid)
end

function FTNewLevelUp:onUpgrage(  )
    -- 升级完成
    self.m_isLevelUp = true
	self:refreshView(true)
	self.ui.m_particleHead:stopAllActions()
    local delay = cc.DelayTime:create(0.65)
    local func = cc.CallFunc:create(function ( ... )
    	self.ui.m_particleHead:removeAllChildren()
    	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    	local plistPath = rootPath.."skinparticle/"
    	for index = 1,8 do
            local particle = ParticleController:call("createParticleForLua", plistPath..'fangzhenlp_'..index)
            if particle then
                self.ui.m_particleHead:addChild(particle)
            end
        end
    end)
    local seq = cc.Sequence:create(delay,func)
    self.ui.m_particleHead:runAction(seq)
end

function FTNewLevelUp:onEnter()
    gNotifierCenter:listen(Events.FormationTrainUpgrage, self.onUpgrage, self)--升级
end

function FTNewLevelUp:onExit()
	gNotifierCenter:ignoreScope(self)
	if self.m_isLevelUp then
		gNotifierCenter:trigger(Events.FTNewLevelUpDone, self.ftObj.uuid)
	end
end

return FTNewLevelUp
