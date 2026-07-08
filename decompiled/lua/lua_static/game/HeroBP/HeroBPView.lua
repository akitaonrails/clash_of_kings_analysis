--英雄BP界面
local HeroBPView = class("HeroBPView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local HeroBPConfig = Drequire("game.HeroBP.HeroBPConfig")
function HeroBPView:create(actId)
    local view = HeroBPView.new(actId)
    if actId ~= "57652" then

        local path = "game.HeroBP.HeroBPView_ui"
	    GlobalDataCtr.LoadLayerByCokPayment(path,view,0,GlobalDataCtr.getContentSizeByCokPayment(view),75,"m_RootNode")
        GlobalDataCtr.setViewCokPaymentNoConsize(true)

     --   Drequire("game.HeroBP.HeroBPView_ui"):create(view, 0)
    end
    if view:initView() then return view end
end


function HeroBPView:onCleanup()
     if self.actId ~= "57652" then
         GlobalDataCtr.setViewCokPaymentNoConsize(false)
     end  
    
end 

function HeroBPView:ctor(actId)
    self.ctrl = require("game.HeroBP.HeroBPController").getInstance()
    self.actId = actId
    self.config = HeroBPConfig:getConfig(actId)
    self.curTag = 1
    self:initConfig()
end
function HeroBPView:initConfig()
    self.m_allRwdNum = atoi(CCCommonUtilsForLua:getPropByIdGroup("data_config","bp_receive_config","k1"))
    self.bgPic = {}
    local para1 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",   self.actId, "para1")
    --para1 = "53591;HeroBPView_4|53592;HeroBPView_03"
    for i,v in ipairs ( string.split(para1,"|"))do 
         local temp = string.split(v,";")
         if not  self.bgPic[temp[1]] then
             self.bgPic[temp[1]] = temp[2]
         end
    end
    self.skinData = {}
    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",   self.actId, "para2")
    --para2 = "53556:181502,176764,176764;215147,176764,176764"
    if para2 == "" then return end
    for i,v in ipairs ( string.split(para2,"|"))do 
        local temp = string.split(v,":")
        local heroId = temp[1]
        if not  self.skinData[heroId] then
            self.skinData[heroId] = {}
            local temp1 =  string.splitNSep(temp[2],";,")
            for j,value in ipairs (temp1 )do 
                local info = {id = value[1],name = getLang(value[2]),desc = getLang(value[3])}
                table.insert(self.skinData[heroId],info)
            end
        end
   end
end

function HeroBPView:initTableViewByOwner()
    --创建任务列表 TableView
    TableViewSmoker:createView(self.ui, "m_tbTask", "game.HeroBP.HeroBPTaskCell", 1, 5, self.config.cellCCBI)
end

function HeroBPView:initView()
    HeroBPConfig:loadRes(self.actId)
    if self.actId == "57652" then
         -- 魔宠bp
        utils.getExtendClass( "Template_ui" ):create(self,self.config.uiCCBI..".ccbi",0,nil,true, {"onClickBtnSkin","onClickBtnSkin","onClickExplore"})
        self:initTableViewByOwner()
    else
        -- 一键领取
        self.ui.m_btnAllRwd:setVisible(false)
    end
    --创建 标题按钮 TableView
    self.ui.m_oneTitleNode:setVisible(false)
    
    self.ui.m_tbTask:unregisterScriptHandler(cc.TABLECELL_SIZE_AT_INDEX)
    self.ui.m_tbTask:registerScriptHandler(function(tab, idx)  return self:tableTaskCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX) 
    
    return true
end
function HeroBPView:setTBTitleBtn()
    local function getTitleData()
        return self.ctrl:getActData(self.actId).taskTypeData
    end
    --创建tableView
    local listViewSize = self.ui.m_listTableView:getContentSize()
    local function touchFunc(cell)
        if cell then
            local idx = cell:getIdx() + 1
            if idx == self.curTag then return end
            self:setTitleBtnSelect(self.curTag,false)
            self.curTag = idx
            self:refreshUI(true)
        end
    end
    local function cellSizeFunc(view, index)
       
        local num = math.min(3.5,#getTitleData())
        local width = 640/num
        return  CCSize(width,70) 
    end
    local function createFunc(index)  
        local size = cellSizeFunc(nil, index)
        local cell = Drequire("game.HeroBP.HeroBPBtnCell"):create(size)
        cell:refreshCell( getTitleData()[index + 1])      
        return  cell 
    end

    local function refreshFunc(cell, index)	  
        cell:refreshCell( getTitleData()[index + 1])           
    end
 
    local function numFunc()
        return #getTitleData()
    end
    if  not self.TBTitleBtn then
        self.TBTitleBtn = Drequire("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionHorizontal,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            numFunc     = numFunc,
            cellSizeFunc = cellSizeFunc,
            touchFunc = touchFunc
        })
        self.ui.m_listTableView:addChild(self.TBTitleBtn)  
    else
        self.TBTitleBtn:reloadData()
    end
end
function HeroBPView:setTitleBtnSelect(index,isSelect)
    local data = self.ctrl:getTypeData(self.actId,index)
    if data then
        data.isSelect = isSelect
    end
end
function HeroBPView:tableTaskCellAtIndex(tab, idx)

    local data = self.ctrl:getTypeData(self.actId,self.curTag)
    if table.isNilOrEmpty(data.tasks) then return nil end
    local cell = tab:dequeueCell() 
    if nil == cell then
        cell = Drequire("game.HeroBP.HeroBPTaskCell"):create(self.config.cellCCBI)
    end
    cell:refreshCell(data.tasks[idx+1], idx)
    return cell
end


function HeroBPView:refreshUI(istitleTouch)
  
    if self.config.upFuncName ~= "" then
        self[self.config.upFuncName](self)
     end
    local actData = self.ctrl:getActData(self.actId)
    local data = actData.taskTypeData[self.curTag]
    if istitleTouch then
        TableViewSmoker:refreshTableView(self.ui, "m_tbTask", data.tasks)
    else
        local offest = self.ui.m_tbTask:getContentOffset()
        TableViewSmoker:refreshTableView(self.ui, "m_tbTask", data.tasks)
        if offest.y <= 0 then
            self.ui.m_tbTask:setContentOffset(cc.p(0,offest.y))
        end
    end
    
    self.missionIds = {}
    -- HeroBP
    if self.actId == "57607" or self.actId == "57678" then
        local sourceData = data.tasks or {}
        local mIndex = 1
        for k=1, #sourceData do
            if mIndex > self.m_allRwdNum then 
                break 
            else 
                if sourceData[k].status  == self.ctrl.taskState.FINISH_NOT_REWARD then 
                    self.missionIds[mIndex] = tostring(sourceData[k].id)
                    mIndex = mIndex + 1
                end
            end
        end
        self.ui.m_btnAllRwd:setVisible(#self.missionIds > 0 and isFunOpenByKey(self.config.funOpenAllReward))
    end

    --标题
    self:setTitleBtnSelect(self.curTag,true)
    
    local offestBtn = self.TBTitleBtn and self.TBTitleBtn:getContentOffset()
    self:setTBTitleBtn()
    if offestBtn and offestBtn.x <= 0 then
       self.TBTitleBtn:setContentOffset(cc.p(offestBtn.x,0))
    end
    --倒计时
    if data.endTime > getTimeStamp() then
        if not self.entry then
            self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
                self:updateTime(dt)
                    end, 1, false))
             self:updateTime(0)
        end
    end
end

function HeroBPView:onEnter()
    local name = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",   self.actId, "name")
    self:setTitleName(getLang(name))
    self.ctrl:reqData(self.actId)
    registerScriptObserver(self, self.paySuccess, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshUI, "HeroBP_refresh")
    registerScriptObserver(self, self.refreshUI, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    registerScriptObserver(self, self.delayRefreshView, "HeroBP_OnAllReceive")
end
function HeroBPView:paySuccess(  )
    self.ctrl:reqData(self.actId)
end
function HeroBPView:onExit()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "HeroBP_refresh")
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    unregisterScriptObserver(self, "HeroBP_OnAllReceive")
    self:setTitleBtnSelect(self.curTag,false)
end

---活动倒计时
function HeroBPView:updateTime(dt)
    local data = self.ctrl:getTypeData(self.actId,self.curTag)
	if not data.endTime then return end
	 local leftTime = data.endTime -  getTimeStamp()
	if leftTime > 0 then
		self.ui.m_lbTime:setString(getLang("150889", CC_SECTOA(leftTime)))
	else
		self.ui.m_lbTime:setString(getLang("150889"))
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
	end
	
end
function HeroBPView:onClickPage(pSender, event)
    local tag = pSender:getTag()
    if tag < 1 or tag > 3 then
       return
    end
    if self.curTag ~= tag then
        self.curTag = tag
        self:refreshUI()
        
    end
end
function HeroBPView:onClickExplore( )

    if self.config.jumpFunc then
        self[self.config.jumpFunc](self)
    end
end
function HeroBPView:onClickBtnSkin(pSender, event)
    local tag = pSender:getTag()
    if tag < 1 or tag > 2 then
       return
    end
    local actData = self.ctrl:getActData(self.actId)
    local data = actData.taskTypeData[self.curTag]
    local heroId = data.heroId
    --heroId = "53556"
    local skin = self.skinData[heroId]
    if not skin then return end
    local data = skin[tag]
    local ccbi = {"HeroBPClothView.ccbi","BattlePassAvatarPreView.ccbi"}  
     data.ccbi = ccbi[tag]
    if tag == 1 then
        data.heroId = heroId
    end
   
    local view = Drequire("game.HeroBP.HeroBPClothView"):create(data)
    PopupViewController:call("addPopupView", view)
end
function HeroBPView:changeBG()
    local data = self.ctrl:getTypeData(self.actId,self.curTag)
    if self.lastHeroId ~= data.heroId then
        self.ui.m_bgNode:removeAllChildren()
        local heroId = data.heroId
        local bgPic = self.bgPic[heroId] or "HeroBPView_4"
        local bg = CCLoadSprite:createSprite(bgPic..".png")
        self.ui.m_bgNode:addChild(bg)
        self.lastHeroId = data.heroId

        --刷新皮肤
       -- heroId = "53556"
        local skinData = self.skinData[heroId]
        self.ui.m_nodeAvatar:setVisible( skinData and skinData[1] ~= nil)
        self.ui.m_nodeCloth:setVisible( skinData and skinData[2] ~= nil)
        if not skinData then return end 
        CCLoadSprite:call("loadDynamicResourceByName", string.format("hero_body_%s_face", heroId))
        CCLoadSprite:call("loadDynamicResourceByName", string.format("hero_skin_%s", heroId))
        for i,v in ipairs(skinData) do
            local picName = ""
            if i == 1 then
                picName = CCCommonUtilsForLua:call("getPropByIdGroup","hero_avatar_chuzheng",v.id,"suitIcon") 
            else
                picName =CCCommonUtilsForLua:call("getPropByIdGroup","goods",v.id,"icon")
            end
            self.ui["m_nodeSkin"..i]:removeAllChildren()
            local icon = CCLoadSprite:createSprite(picName..".png")
            CCCommonUtilsForLua:setSpriteMaxSize(icon, 65, true)
            self.ui["m_nodeSkin"..i]:addChild(icon)
        end
    end
end

function HeroBPView:jumpHero()
    local data = self.ctrl:getTypeData(self.actId,self.curTag)
    local heroId = data.heroId
    --跳转英雄界面
   
		local data =  
		{ 
			[1]  =  heroId
		}
		local view = Drequire( "game.hero.NewUI_v2.HeroMainView"):create(heroId, data, true)
		PopupViewController:call("addPopupInView", view)
end
function HeroBPView:changePet()
    local data = self.ctrl:getTypeData(self.actId,self.curTag)
    local petId = data.heroId
    if self.lastPetId == petId then return end
    self.lastPetId = petId
    local petModel = NCPetController:getInstance():getPetModel()
    local petInfo = petModel:getPetListInfo(petId)
    local baseConfig = petInfo.baseConfig
    --创建spine
    self.ui.m_bgNode:removeAllChildren()
    local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
    local aniNode = NCPetBaseInfo:getPetAnimation(baseConfig)
    if aniNode then
        self.ui.m_bgNode:addChild(aniNode)
    end
end
function HeroBPView:jumpPet()
    local data = self.ctrl:getTypeData(self.actId,self.curTag)
    local petId = data.heroId
    local view = Drequire('game.NightCity.nightPet.view.NCPetDetailView'):createWithPetId(petId)
    PopupViewController:addPopupInView(view)
end

function HeroBPView:onClickAllReward()
	local lenNum = #self.missionIds
	if lenNum == 0 then return end
	local missionIdsStr = table.concat(self.missionIds, ";", 1, lenNum) or ""
	if missionIdsStr ~= "" then
    	self.ctrl:reqAllReward(missionIdsStr, self.actId)
	end
end

function HeroBPView:delayRefreshView()
	local function callback()
        self.ctrl:reqData(self.actId)
	end
	performWithDelay(self, callback, 1.0)
end

return HeroBPView
