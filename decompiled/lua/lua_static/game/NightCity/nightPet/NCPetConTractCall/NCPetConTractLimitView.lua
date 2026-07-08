--宠物召唤 限定活动界面
local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
local NCPetConTractLimitView = class("NCPetConTractLimitView", cc.Node)

local NCPetConTractLimitCell = class("NCPetConTractLimitCell",function()
    return CCTableViewCell:new()
end)
local NCPetConTractLimitPet = class("NCPetConTractLimitPet",function()
    return CCTableViewCell:new()
end)
local NCPetConTractCallCtl = require("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractCallCtl").getInstance()
local CIRCLE_TB = {
      UP = 1,--上边circletableview显示
      DOWN = 2--下边circletableview显示
}

local OFFSET_X = 30
function NCPetConTractLimitView:create(limitData)
    local view = NCPetConTractLimitView.new()
    Drequire("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractLimitView_ui"):create(view, 0)
    if view:initView(limitData) then return view end
end
function NCPetConTractLimitView:initView(limitData)
    CCLoadSprite:call("loadDynamicResourceByName", "goods_01")
    if  table.isNilOrEmpty(limitData) then
        return
    end
    --circletableview
    self.curIdx = {0,0}
    self.parentNode = {self.ui.m_listNode,self.ui.m_nodePetList}
    self.circleTB = {}
    self.tblCell = {NCPetConTractLimitCell,NCPetConTractLimitPet}
    self.circleData = {{},{}}
    self.circleData[CIRCLE_TB.UP] = limitData
    --下边宠物数据
    local petData = {}
    for i,v in ipairs(limitData) do
        local _,data = NCPetConTractCallCtl:getLimitActConfig(v.itemId)
        if data then
            petData = data
            break
        end
    end
    self.circleData[CIRCLE_TB.DOWN] = petData

    self:initCircleTableView(CIRCLE_TB.UP)
    self:setDownVisible(not table.isNilOrEmpty(self.circleData[CIRCLE_TB.DOWN]))
    self:initCircleTableView(CIRCLE_TB.DOWN)

   return true
end



function NCPetConTractLimitView:initCircleTableView(type)

    local data =   self.circleData[type]
    if table.isNilOrEmpty(data) then return end
    local num = #data
    local listSize =self.parentNode[type]:getContentSize()
    local function createFunc(index)
        local cell = self.tblCell[type]:create(data[index+1])
        if cell then 
            cell:refreshCell(data[index+1])
        end
        return cell
    end
    local function refreshFunc(cell, index)
        if cell then
            cell:refreshCell(data[index+1])
        end
    end
    local function cellMoveEvent(cell, index)
        --self.curIdx[type] = index %num +1
        self.curIdx[type] = index
       
        if  type == CIRCLE_TB.UP and self.selectSpr then 
            self.selectSpr:setPosition(ccp((self.curIdx[CIRCLE_TB.UP])*OFFSET_X,0))
        end
    end
  
    --TableViewPage 
    self.circleTB[type] = require("game.utility.TableViewCircle").new({
    	size = listSize,
        direction   = kCCScrollViewDirectionHorizontal,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellMoveEvent = cellMoveEvent,
        cellNum     = num,
        cellSize    = listSize,
    })
    self.parentNode[type]:addChild(  self.circleTB[type])
    if  type == CIRCLE_TB.UP and  num > 1 then 
        self:initLine(num)
        self:runMoveAction()
    end
end

function NCPetConTractLimitView:refreshPet(petData)
    self.circleData[CIRCLE_TB.DOWN] = petData
    self.circleTB[CIRCLE_TB.DOWN]:reloadData()
    
end

function NCPetConTractLimitView:initLine(num)
    CCLoadSprite:call("doResourceByCommonIndex", 513, true)
    local width = (num - 1)*OFFSET_X 
    for i=1,num do
        local bg = CCLoadSprite:createSprite("Gold_02_gold_new.png")
        bg:setPosition(ccp((i-1)*OFFSET_X,0))
        self.ui.m_lineNode:addChild(bg)
    end
    self.ui.m_lineNode:setPositionX(self.ui.m_lineNode:getPositionX() - width/2)
    local selectSpr = CCLoadSprite:createSprite("Gold_01_gold_new.png")
    self.ui.m_lineNode:addChild(selectSpr)
    selectSpr:setPosition(ccp((self.curIdx[CIRCLE_TB.UP])*OFFSET_X,0))
    self.selectSpr = selectSpr
end
function NCPetConTractLimitView:runMoveAction()
    --每隔5秒播一次翻页
    local delayTime = cc.DelayTime:create(5)
    local callFunc = cc.CallFunc:create(function ()
        self.circleTB[CIRCLE_TB.UP]:moveNextCell(self.curIdx[CIRCLE_TB.UP] +1  )
    end)
    local sequence = cc.Sequence:create(delayTime,callFunc)
    self:stopAllActions()
    self:runAction(cc.RepeatForever:create(sequence))
end

function NCPetConTractLimitView:setDownVisible(is)
    self.ui.m_nodePet:setVisible(is)
end
function NCPetConTractLimitView:isDownVisible()
    return self.ui.m_nodePet:isVisible()
end
function NCPetConTractLimitView:onClickArrow(pSender, event)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local tag = pSender:getTag()
    local direct = tag == 2 and -1 or 1
    pSender:setEnabled(false)
    pSender:runAction(utils.getDelayAction(0.2,function (  )
        pSender:setEnabled(true)
	end))
    self.circleTB[CIRCLE_TB.DOWN] :moveNextCell( self.curIdx[CIRCLE_TB.DOWN] + direct)
end

function NCPetConTractLimitView:onClickHelp()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52237036"),{title = getLang("52237034")})
	PopupViewController:addPopupView(view)
end
function NCPetConTractLimitView:onExit()

end
function NCPetConTractLimitView:onEnter()
 
end

---NCPetConTractLimitCell--------------
function NCPetConTractLimitCell:create()
    local view = NCPetConTractLimitCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NCPetConTractLimitCell.ccbi",0,nil,true,{'onClickInfo'})
    return view
end
function NCPetConTractLimitCell:refreshCell(info,idx)
    local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",info.itemId,"icon")
    local sf = CCLoadSprite:call("getSF", iconName..".png")
    self.ui.m_sprItem:setSpriteFrame(sf)
    self.ui.m_lb1:setString(getLang("671371"))
    local config,_ = NCPetConTractCallCtl:getLimitActConfig(info.itemId) 
    local startTime = os.date("!%Y.%m.%d",info.startTime/1000)
    local endTime =  os.date("!%Y.%m.%d",info.endTime/1000)
    --服务器发过来的时间
    self.ui.m_lbTime:setString(startTime.."-"..endTime)
    if not config then return end
    self.ui.m_lbDesc1:setString(getLang(config.desc))
    self.detailDesc = config.detailDesc 
    --前端配置的时间
    if config.startTime and config.endTime then
        self.ui.m_lbTime:setString(config.startTime.."-"..config.endTime)
    end
    self:showPar()
end
function NCPetConTractLimitCell:setTxtVisible(isVisible)
    self.ui.m_lbTime:setVisible(isVisible)
end
function NCPetConTractLimitCell:onEnter()
   
end
function NCPetConTractLimitCell:onExit()
    
end
function NCPetConTractLimitCell:showPar()
    if self.par then return end
    local params = {}
    params.tblParticles ={"pets_activity.plist","pets_guangshu.plist"}
    params.tblPositions = {cc.p(12,22),cc.p(95,37)}
    params.isCreateNewParNode = true
    params.scale =1
    self.par = createParticlesNode(params)
    self.ui.m_nodePar:addChild(self.par )
end
function NCPetConTractLimitCell:onClickInfo()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire('game.NightCity.nightPet.view.NCPetDialog'):create({title = getLang('52145679'),content = getLang(self.detailDesc)})
    PopupViewController:addPopupView(view)
end


--限定的宠物cell----------------------------------
function NCPetConTractLimitPet:create()
    local view = NCPetConTractLimitPet.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NCPetConTractLimitPet.ccbi",0,nil,true,{'onClickInfo'})
    return view
end

function NCPetConTractLimitPet:refreshCell(info,idx)
   
    local petModel = NCPetController:getInstance():getPetModel()
    local petInfo = petModel:getPetListInfo(info.petId)
    local baseConfig = petInfo.baseConfig
    --spine
    local aniNode = NCPetBaseInfo:getPetAnimation(baseConfig)
    self.ui.m_nodeSpine:removeAllChildren()
    self.ui.m_nodeSpine:addChild(aniNode)
    self:setSpineRes(info.resId,aniNode)
    --品质
    NCPetBaseInfo:setPetRarity( self.ui.m_sprRarity,baseConfig.value)
    --魔物名字
    self.ui.m_lbStone:setString(getLang(baseConfig.name))
    self:createDescScrollView(getLang(info.dialog))
    local  petObj = {baseConfig = baseConfig}
    local skillGroup = petModel:getPetSkillList(petObj)
    local skillInfos = skillGroup[1]
    self.skillInfos = skillInfos
    --技能图标 只展示2个,其他点击叹号能看见
    for i=1,2 do
        local skillIcon = self.ui["m_sprIcon"..i]
        skillIcon:setVisible(skillInfos[i] ~= nil)
        NCPetBaseInfo:setPetSkillIcon(skillIcon, skillInfos[i].groupConfig)
    end
    self:showPar()
end
function NCPetConTractLimitPet:setSpineRes(resId,aniNode)
    if not resId or resId == "" or not aniNode then return end
    local petConfigModel =  NCPetController:getInstance():getConfigModel()
    local resConfig = petConfigModel:getNightPetResConfigById(resId)
    local zoom = tonumber(resConfig.zoom) or 1
    aniNode:setScale(zoom)
    local effect_offset = resConfig.effect_offset or ''
    effect_offset = string.split(effect_offset, ';')
    if #effect_offset>=2 then
        aniNode:setPosition(ccp(tonumber(effect_offset[1]), tonumber(effect_offset[2])))
    end
end

function NCPetConTractLimitPet:createDescScrollView(desc)
    local viewSize = self.ui.m_nodeDesc:getContentSize()
	viewSize = CCSize(viewSize.width, viewSize.height)
    if not self.scrollView then
        local scrollView = cc.ScrollView:create()
        scrollView:setViewSize(viewSize)
        scrollView:setPosition(CCPoint(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        scrollView:setClippingToBounds(true)
        scrollView:setBounceable(true)
        self.ui.m_nodeDesc:addChild(scrollView)  
        local desLabel = cc.Label:createWithSystemFont(desc, "Helvetica", 16, cc.size(viewSize.width,0))
        desLabel:setColor(cc.c3b(237, 197, 163))
        scrollView:addChild(desLabel)
        local contentSize = desLabel:getContentSize()
        scrollView:setContentSize(contentSize)
        scrollView:setContentOffset(cc.p(0, viewSize.height - contentSize.height))
        scrollView:setTouchEnabled(contentSize.height > viewSize.height)	
        self.scrollView = scrollView
        self.desLabel = desLabel
    end
    self.desLabel:setString(desc)
    local contentSize = self.desLabel:getContentSize()
    self.scrollView:setContentSize(contentSize)
    self.scrollView:setContentOffset(cc.p(0, viewSize.height - contentSize.height))
    self.scrollView:setTouchEnabled(contentSize.height > viewSize.height)
end

function NCPetConTractLimitPet:showPar()
    if  self.par then
        return
    end
    local params = {}
    params.tblParticles ={"pets_prizepooldisplay_1.plist","pets_prizepooldisplay_2.plist","pets_prizepooldisplay_3.plist","pets_prizepooldisplay_3.plist"}
    params.tblPositions = {cc.p(-2,-1),cc.p(-2,-1),cc.p(-2,129),cc.p(-2,-132)}
    params.isCreateNewParNode = true
    params.scale =1
    self.par = createParticlesNode(params)
    self.ui.m_nodePar:addChild( self.par)
end
function NCPetConTractLimitPet:onEnter()
end
function NCPetConTractLimitPet:onExit()
    
end
function NCPetConTractLimitPet:onClickInfo()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire('game.NightCity.nightPet.NCPetConTractCall.NCPetLimitSkillDialog'):create( self.skillInfos)
    PopupViewController:addPopupView(view)
end
return NCPetConTractLimitView
