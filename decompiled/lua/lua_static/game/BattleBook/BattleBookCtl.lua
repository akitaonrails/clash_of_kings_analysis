--战技书 控制类
local BattleBookCtl = class("BattleBookCtl")

local _BattleBookInstance = nil
local BattleBookConst = require("game.BattleBook.BattleBookConst")
function BattleBookCtl.getInstance()
    if not _BattleBookInstance then
        _BattleBookInstance = BattleBookCtl.new()
    end
    return _BattleBookInstance
end
function BattleBookCtl:ctor()
    self.bookInfos = {}--已创建战技书数据
    self.bookUuids = {}--已创建战技书uuid唯一键
    self.guardBookUuids = ""--守城战技书
end

function BattleBookCtl:getBookInfoByUuid(uuid)
    if self.bookInfos[uuid]then
      return  self.bookInfos[uuid]
    end
end
function BattleBookCtl:getCreateBookUuid()
    return self.bookUuids or {}
end
function BattleBookCtl:getConfig()
    if not self.config then
        self.config = require("game.BattleBook.BattleBookConfig"):create()
    end
    return  self.config
end
function BattleBookCtl:updateBookInfo(bookInfo)
    if  not self.bookInfos[bookInfo.uuid] then
        table.insert(self.bookUuids,bookInfo.uuid)
    end
    local levels = {}
    local activeGenerations = {}--记录激活的页数
    if bookInfo.armyId then
        bookInfo.armyType = tonumber(bookInfo.armyId)
    end
   
    if bookInfo.generation then
        bookInfo.generation = tonumber(bookInfo.generation)
    end
    if bookInfo.onType then
        bookInfo.onType = tonumber(bookInfo.onType)
    end
    if bookInfo.levels then
        local levelsStr = string.split(bookInfo.levels,"|")
        for i,lvSTR in ipairs(levelsStr) do
            lvSTR = string.split(lvSTR,";")
            local idx = tonumber(lvSTR[1])
            levels[idx] = tonumber(lvSTR[2])
            if idx%6 == 0 then
                activeGenerations[idx/6] = true
            end
        end
        bookInfo.levels = levels
    end
    bookInfo.activeGenerations = activeGenerations
    self.bookInfos[bookInfo.uuid] = bookInfo

    if (string.isNilOrEmpty(self.guardBookUuids) or bookInfo.uuid == self.guardBookUuids) and bookInfo.onType == BattleBookConst.WEARTYPE.ZHENFA then
        if bookInfo.state == "1" then
            self.guardBookUuids = bookInfo.uuid 
        elseif  bookInfo.state == "0" and not string.isNilOrEmpty(self.guardBookUuids) then
            self.guardBookUuids = ""
        end
    end
end
function BattleBookCtl:getGuardBookUuid()
    return self.guardBookUuids
end
function BattleBookCtl:getBallPro(level,baseConfig)
    local maxLv = tonumber( baseConfig.maxLv)
    return math.min(1,level/maxLv)
end
function BattleBookCtl:getBookPro(bookInfo)
    local config = self:getConfig()
    local activatesState,curMaxNum = self:getIsActivate(bookInfo)
    local maxNum = activatesState and config:getMaxGeneration() or curMaxNum
    local pro = 0
    for generation = 1, maxNum do
        local baseGroup = config:getBaseConfigsByArmy(generation,bookInfo.armyType)
        --书的兵种技能
        for i,v in ipairs(baseGroup) do
            local level = bookInfo and bookInfo.levels[tonumber(v.index)] or 0 
            pro = pro + self:getBallPro(level,v)
        end
    end
    return math.min(1,pro/(maxNum*6)) 
end
--获取激活状态和最大解锁页
function BattleBookCtl:getIsActivate(bookInfo)
    local config = self:getConfig()
    local maxGeneration = config:getMaxGeneration()
    local generation = 1
    for generationIdx, state in pairs(bookInfo.activeGenerations) do
        if state and generationIdx > generation then
            generation = generationIdx
        end
    end
    local activatesState = generation>=1 and maxGeneration>1
    return activatesState, generation
end

-- 获取某页是否激活
function BattleBookCtl:getActivateState(bookInfo, generation)
    if bookInfo and bookInfo.activeGenerations then
        return bookInfo.activeGenerations[generation]
    end
    return false
end
--主界面数据
function BattleBookCtl:reqData(callBack)
    utils.requestServer( 'tactics.getData', 
        {}, nil, function ( tbl )
        --dump(tbl,"ReturnActCtl:reqData----")

        self.bookInfos = {}
        self.bookUuids = {}
        self.guardBookUuids = ""
        if tbl.books then
        table.sort(tbl.books,function(a,b)
            return tonumber(a.createTime) < tonumber(b.createTime)
        end)
            for i,v in ipairs(tbl.books) do
                self:updateBookInfo(v)
            end
        end
        if tbl.generalId then
            self.guideSelectHero = tbl.generalId
        end
        if callBack then
            callBack()
        end
        self:getEvent('msg_BattleBook_refresh'):emit()
    end ,nil)
end
--创建战技书
function BattleBookCtl:reqCreateBook(generation,armyType,bookName)
    utils.requestServer( 'tactics.createBook', 
    {{"armyType",CCString:create(armyType)},{"generation",CCString:create(generation)},{"bookName",CCString:create(bookName)}}, nil, function ( tbl )
    --dump(tbl,"ReturnActCtl:reqData----")
    self:updateBookInfo(tbl.books)
    self:getEvent('msg_BattleBook_refresh'):emit(tbl.books.uuid)
    end ,nil)
end

--改名字
function BattleBookCtl:reqChangeName(uuid,bookName)
    utils.requestServer( 'tactics.modifyBookName', 
    {{"uuid",CCString:create(uuid)},{"bookName",CCString:create(bookName)}}, nil, function ( tbl )
    --dump(tbl,"ReturnActCtl:reqData----")
    self:updateBookInfo(tbl.books)
    self:getEvent('msg_BattleBook_changename'):emit()
    end ,nil)
end
--更换兵种
function BattleBookCtl:reqChangeArmy(uuid,armyType)
    utils.requestServer( 'tactics.modifyBook', 
    {{"uuid",CCString:create(uuid)},{"armyType",CCString:create(armyType)}}, nil, function ( tbl )
    --dump(tbl,"ReturnActCtl:reqData----")
    self:updateBookInfo(tbl.books)
    self:getEvent('msg_BattleBook_refresh'):emit(tbl.books.uuid)
    end ,nil)
end
--升级普通战绩书
function BattleBookCtl:reqUP(uuid,index)
    utils.requestServer( 'tactics.upLevelBook', 
    {{"uuid",CCString:create(uuid)},{"index",CCInteger:create(index)}}, nil, function ( tbl )
    --dump(tbl,"ReturnActCtl:reqData----")
    self:updateBookInfo(tbl.books)
    self:getEvent('msg_BattleBook_refresh'):emit(tbl.books.uuid)
    end ,nil)
end
--升级进阶战技书
function BattleBookCtl:reqAdvanceUP(uuid,index)
    utils.requestServer( 'tactics.upAdvanceLevelBook', 
    {{"uuid",CCString:create(uuid)},{"index",CCInteger:create(index)}}, nil, function ( tbl )
    --dump(tbl,"ReturnActCtl:reqData----")
    self:updateBookInfo(tbl.books)
    self:getEvent('msg_BattleBook_refresh'):emit(tbl.books.uuid)
    end ,nil)
end
--英雄穿戴
function BattleBookCtl:reqWear(uuid,onType,on)
    utils.requestServer( 'tactics.put_on_off', 
    {{"uuid",CCString:create(uuid)},{"operType",CCInteger:create(1)},
    {"onType",CCInteger:create(onType)},{"on",CCString:create(on)}}, nil, function ( tbl )
    --dump(tbl,"ReturnActCtl:reqData----")
    
    self:reqData()
    end ,nil)
end
--引导选择英雄
function BattleBookCtl:reqSelectHero(id)
    utils.requestServer( 'tactics.choice_general', 
    {{"generalId",CCString:create(id)}}, nil, function ( tbl )
       self.guideSelectHero = id
    end ,nil)
end
--设置守城
--operType 1.设置守城 2.取消守城
function BattleBookCtl:reqOperateGuard(uuid,operType)
    utils.requestServer( 'tactics.operateGuard', 
    {{"uuid",CCString:create(uuid)},{"operType",CCInteger:create(operType)}}, nil, function ( tbl )
       -- self:updateBookInfo(tbl.books)
        self:reqData()
        self:getEvent('msg_BattleBook_refresh'):emit(tbl.books.uuid)
    end ,nil)
end
--设置大技能生效 激活取消 index 大技能球index 6和12对 其他错
function BattleBookCtl:reqSetEffectiveIndex(uuid,index)
    utils.requestServer( 'tactics.setEffectiveIndex', 
    {{"uuid",CCString:create(uuid)},{"index",CCInteger:create(index)}}, nil, function ( tbl )
        self:updateBookInfo(tbl.books)
        self:getEvent('msg_BattleBook_refresh'):emit(tbl.books.uuid)
    end ,nil)
end
--根据战技书代数激活对应技能
function BattleBookCtl:reqActivateSkill(uuid,generation)
    utils.requestServer( 'tactics.activateskill', 
    {{"uuid",CCString:create(uuid)},{"generation",CCInteger:create(generation)}}, nil, function ( tbl )
        self:updateBookInfo(tbl.books)
        self:getEvent('msg_BattleBook_refresh'):emit(tbl.books.uuid)
    end ,nil)
end

--一键升级
function BattleBookCtl:reqOneKeyLevelUpData(uuid, pageIndex)
    utils.requestServer( 'tactics.upLevelBookOnclick', 
    {{"uuid",CCString:create(uuid)},{"page",CCInteger:create(pageIndex)}}, nil, function ( tbl )
        self:updateBookInfo(tbl.books)
        self:getEvent('msg_BattleBook_refresh'):emit(tbl.books.uuid)
    end ,nil)
end
--
function BattleBookCtl:getBookInfoByHeroId(heroId)
    for k,v in pairs(self.bookInfos) do
         if heroId == v.on and v.onType == BattleBookConst.WEARTYPE.HERO then
            return v
         end
     end
end

--未穿戴的技能书总战力
function BattleBookCtl:getFreeBooksTotalPower()
    local power = 0
    if self.otherSummaryData == nil then
        self.otherSummaryData = CCCommonUtilsForLua:call("getPropByIdGroup", "power_summary", "Other_TacticsBook", "formulaIds")
    end

    if self.otherSummaryData == "" then
        return power
    end
    local summary_data_ids = string.split(self.otherSummaryData, ";") 
    for index, value in ipairs(summary_data_ids) do
        if value == "Single_TacticsBook" then
            for k,v in pairs(self.bookInfos) do
                if self:getbookWearOrigin(v.uuid) == BattleBookConst.WEARTYPE.NOT then
                    power = power + self:getSingleBookPower(v)
                end
            end
        end
    end

    return power
end

--城防的技能书总战力
function BattleBookCtl:getCityDefBooksTotalPower()
    local power = 0
    if self.cityDefSummaryData == nil then
        self.cityDefSummaryData = CCCommonUtilsForLua:call("getPropByIdGroup", "power_summary", "Def_TacticsBook", "formulaIds")
    end

    if self.cityDefSummaryData == "" then
        return power
    end
    local summary_data_ids = string.split(self.cityDefSummaryData, ";") 
    for index, value in ipairs(summary_data_ids) do
        if value == "Single_TacticsBook" then
            for k,v in pairs(self.bookInfos) do
                if self:getbookWearOrigin(v.uuid) == BattleBookConst.WEARTYPE_ORIGIN.DEF_CITY then 
                    power = power + self:getSingleBookPower(v)
                end
            end
        end
    end

    return power
end

function BattleBookCtl:getBookPower(bookInfo)
    local power = 0
    if not self:isOpen() or not bookInfo then
        return power
    end
    local aymyType = bookInfo.uuid ~= "" and tonumber(bookInfo.armyType) or 1
    local effectIndex = bookInfo and bookInfo.effectIndex or "6"
    local BattleBookConst = require("game.BattleBook.BattleBookConst")

    local config = self:getConfig()
	local maxGeneration = config:getMaxGeneration()

    for page = 1, maxGeneration do
        if bookInfo and bookInfo.uuid ~= "" then
            local config = self:getConfig()
            local baseConfigs = config:getBaseConfigsByArmy(page, aymyType)
            for i,v in ipairs(baseConfigs) do
                local level = bookInfo and bookInfo.levels[tonumber(v.index)] or 0
                power = power + self:getTacticsBookPower(v.id, tostring(level))
            end
        end
    end

    return power
end

function BattleBookCtl:getSingleBookPower(bookInfo)
    local power = 0
    if not self:isOpen() or not bookInfo then
        return power
    end
    local aymyType = bookInfo.uuid ~= "" and tonumber(bookInfo.armyType) or 1
    local effectIndex = bookInfo and bookInfo.effectIndex or "6"
    local BattleBookConst = require("game.BattleBook.BattleBookConst")

    local config = self:getConfig()
	local maxGeneration = config:getMaxGeneration()

    for page = 1, maxGeneration do
        if bookInfo and bookInfo.uuid ~= "" then
            local config = self:getConfig()
            local baseConfigs = config:getBaseConfigsByArmy(page, aymyType)
            for i,v in ipairs(baseConfigs) do
                local level = bookInfo and bookInfo.levels[tonumber(v.index)] or 0
                power = power + self:getSingleTacticsBookPower(v.id, tostring(level))
            end
        end
    end

    return power
end
--获取服务器的推送
--[[
  push.tacticsbook.march  战技书出征状态推送
  push.tacticsbook.march.return  战技书出征返回状态推送
  push.tacticsbook.guard  战技书守城状态推送
  battleBookUuid(string)  哪个战技书
  state(int)  0,空闲；1，守城; 2,出征 
]]
function BattleBookCtl:onPushBattleBookState(data)
	if data.battleBookUuid then
        local bookInfo = self:getBookInfoByUuid(data.battleBookUuid)
        if bookInfo then
            if  data.state then
                bookInfo.state = data.state
            end
            if data.onType then
                bookInfo.onType = tonumber(data.onType)
            end
            if data.on then
                bookInfo.on = data.on
            end
        end
    end
end

------------------------------------------------
--出征选择战技书相关处理-----------------------------
function BattleBookCtl:todoBattleBook( dict )
	-- c调用的获取信息或者执行操作 
	
  
	local action = dict:objectForKey("action"):getCString()
	if action == 'set_book_name_pic' then
        CCLoadSprite:call("loadDynamicResourceByName", "BattleBook_face")
		--获取阵法页名字
		local bookUuid = dict:objectForKey("battleBookUuid"):getCString()
		local bookInfo = self:getBookInfoByUuid(bookUuid)
        dict:setObject(CCString:create(bookInfo.bookName), 'bookName')
        local bookSpr =  dict:objectForKey("bookSpr")
        local bookNode =  dict:objectForKey("bookNode")
        local scale = dict:objectForKey("iconScale") and dict:objectForKey("iconScale"):getValue() or 0.5
        local bookBG
        local sprName = self:getBookSprName(bookInfo)
        if bookSpr then
            tolua.cast(bookSpr, "cc.Sprite")
            bookSpr:setSpriteFrame(CCLoadSprite:call("loadResource",sprName))
            bookBG = bookSpr
        elseif bookNode then
            tolua.cast(bookNode, "cc.Node")
            local bg = CCLoadSprite:createSprite(sprName)
            bookNode:removeAllChildren()
            bookNode:addChild(bg)
            bookBG = bg
        end
        if bookBG then
            local size = bookBG:getContentSize()
            local armyIcon = self:getAymyIconByType(bookInfo.armyType)
            local aymySpr = CCLoadSprite:createSprite(armyIcon..".png")
            bookBG:removeAllChildren()
            bookBG:addChild(aymySpr)
            aymySpr:setScale(0.65)
            aymySpr:setPosition(ccp(size.width/2+15,size.height/2))
            bookBG:setScale(scale)
        end

    elseif action == 'setBookDefault' then
        --默认战技书
		self:setDefaultBook(dict)
    elseif action == 'checkBattleBookState' then
        self:checkBattleBookState(dict)
	end
end
function BattleBookCtl:getDefaultBook()
    local defalult = ""
	for i,bookUuid in ipairs(self.bookUuids) do
        local bookInfo = self:getBookInfoByUuid(bookUuid)
       
        if bookInfo.onType == BattleBookConst.WEARTYPE.NOT then
            defalult = bookUuid
            break
        end
    end
	return defalult
end
function BattleBookCtl:getDefaultBookWithExclude(id)
    local defalult = ""
	for i,bookUuid in ipairs(self.bookUuids) do
        local bookInfo = self:getBookInfoByUuid(bookUuid)
       
        if bookInfo.onType == BattleBookConst.WEARTYPE.NOT and (id and bookUuid ~= id) then
            defalult = bookUuid
            break
        end
    end
	return defalult
end
function BattleBookCtl:setDefaultBook(dict)
    local defalult = self:getDefaultBook()
	dict:setObject(CCString:create(defalult),"battleBookUuid")
end
function BattleBookCtl:checkBattleBookState(dict)
    local dictData = dictToLuaTable(dict)
    local isOpenAllDeployed = false
    if dictData.isOpenAllDeployed then
        isOpenAllDeployed = dictData.isOpenAllDeployed == "true" and true or false
    end
    if dictData.battleBookUuid ~= nil then
        local bookInfo = self:getBookInfoByUuid(dictData.battleBookUuid)
        if bookInfo then
            if (bookInfo.state == "0" and bookInfo.onType ~= BattleBookConst.WEARTYPE.HERO) or isOpenAllDeployed then
                CCSafeNotificationCenter:postNotification("msg_battleview_bookUuid",CCString:create(dictData.battleBookUuid))
                return true
            else
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("369993"))--683500
                -- CCSafeNotificationCenter:postNotification("msg_battleview_bookUuid",CCString:create(""))
            end
        end
    end
end
function BattleBookCtl:getBookSprName(bookInfo)
    local pngName = "zhanjishu_book.png"
    local activatesState,generation = self:getIsActivate(bookInfo)
    if generation>1 then
        pngName = string.format("zhanjishu_book_%d.png", generation)
    end
    return pngName
end

----------------------------------------------------


--判断是否可装备
function BattleBookCtl:checkbookOnWear(bookUuid)
    --没开的时候只有为穿戴的可装备
    if not CCCommonUtilsForLua:isFunOpenByKey("BookReplacement_open")  then 
       return self:getbookWearOrigin(bookUuid)  == BattleBookConst.WEARTYPE_ORIGIN.NOT
    end

    return self:getbookWearOrigin(bookUuid)  ~= BattleBookConst.WEARTYPE_ORIGIN.MARCH
end 
--或者装备来源 
function BattleBookCtl:getbookWearOrigin(bookUuid)
      local bookInfo = self:getBookInfoByUuid(bookUuid )
      
      local origin = BattleBookConst.WEARTYPE_ORIGIN.NOT

      if bookInfo.onType == BattleBookConst.WEARTYPE.HERO then
         origin = BattleBookConst.WEARTYPE_ORIGIN.HERO
      elseif bookInfo.onType == BattleBookConst.WEARTYPE.ZHENFA then

        if bookInfo.state == "2" then 
           origin = BattleBookConst.WEARTYPE_ORIGIN.MARCH
        elseif bookInfo.state == "1" then
            origin =  BattleBookConst.WEARTYPE_ORIGIN.DEF_CITY
        end 
      end 

      return origin
end 

  
function BattleBookCtl:getOnWearLang(bookUuid)
    local bookInfo = self:getBookInfoByUuid(bookUuid )
    local text = ""
    if bookInfo.onType == BattleBookConst.WEARTYPE.HERO then
        text = getLang('173148')
    elseif bookInfo.onType == BattleBookConst.WEARTYPE.ZHENFA  then
        if bookInfo.state == "2" then
            text = getLang("9700225")
        elseif  bookInfo.state == "1" then
            text = getLang("361087")
        end
    end
    return text
end       
function BattleBookCtl:setBookUI(uiparam,bookUuid)
    local bookInfo = self:getBookInfoByUuid(bookUuid )
    CCLoadSprite:call("loadDynamicResourceByName", "BattleBook_face")
    --兵种
    local armyIcon = self:getAymyIconByType(bookInfo.armyType)
    if uiparam.sprArmy then
        uiparam.sprArmy:setSpriteFrame(CCLoadSprite:call("loadResource", armyIcon..".png"))
        uiparam.sprArmy:setScale(0.65)
    end
    --进度
    if uiparam.s9Pro then
       local pro = self:getBookPro(bookInfo)
       uiparam.s9Pro:setScaleX(pro)
    end
    --名字
    if uiparam.lbName then
        uiparam.lbName:setString(bookInfo.bookName)
    end
    --穿戴
   
    if uiparam.sprWear  and  uiparam.m_pNodeWear then
        uiparam.m_pNodeWear:setVisible(bookInfo.onType ~= BattleBookConst.WEARTYPE.NOT)
        uiparam.sprWear:setScale(1)
        if bookInfo.onType == BattleBookConst.WEARTYPE.HERO then
            --英雄头像
            local heroInfo = HeroManager.getHeroInfoById(bookInfo.on)
            if not heroInfo  then
                return
            end
             uiparam.sprWear:setScale(0.6)
            local picName = HeroManager.getHeroHeadPicName(heroInfo.id)
            uiparam.sprWear:setSpriteFrame(CCLoadSprite:call("loadResource", picName))
        elseif bookInfo.onType == BattleBookConst.WEARTYPE.ZHENFA  then
          --  uiparam.sprWear:setVisible(bookInfo.state == "2")
           if  bookInfo.state == "1" then 
             uiparam.sprWear:setSpriteFrame(CCLoadSprite:call("loadResource", "icon_shoucheng00.png"))
           elseif bookInfo.state == "2" then 
              uiparam.sprWear:setSpriteFrame(CCLoadSprite:call("loadResource", "icon_chuzhan00.png"))
           else 
              uiparam.m_pNodeWear:setVisible(false)
           end 
        end
       
    end
    if uiparam.lbUse then
        local text = ""
        if bookInfo.onType == BattleBookConst.WEARTYPE.HERO then
            text = getLang('173148')
        elseif bookInfo.onType == BattleBookConst.WEARTYPE.ZHENFA  then
            if bookInfo.state == "2" then
                text = getLang("9700225")
            elseif  bookInfo.state == "1" then
                text = getLang("361087")
            end
        end
        uiparam.lbUse:setString(text)
    end
    -- 书皮
    if uiparam.sprBook then
        uiparam.sprBook:setSpriteFrame(CCLoadSprite:call("loadResource", self:getBookSprName(bookInfo)))
    end
end

function BattleBookCtl:addSpine(jsonName,aniName,parent)
    local Utils = Drequire('game.formationTrain.utils.Utils')
    local ani = Utils.createSpine( jsonName,aniName)
    if ani then
        parent:addChild(ani)
    end
    return ani
end



function BattleBookCtl:showBattleBookSelectView(bookUuid,dict,heroId)
    --战技书替换阵法佩戴
    local view = Drequire("game.BattleBook.BattleBookSelectView"):create(bookUuid,dict,heroId)
    PopupViewController:addPopupView(view)
   
end
function BattleBookCtl:getAymyIconByType(armyType)
    return BattleBookConst.ARMY_ICON[tonumber(armyType)]
end
function BattleBookCtl:getAymySelectIconByType(armyType)
    return BattleBookConst.ARMY_SELECT_ICON[tonumber(armyType)]
end
function BattleBookCtl:getBallScale(pos)
    return BattleBookConst.BALL_SCALE[tonumber(pos)]
end
function BattleBookCtl:startGuide()
    if isCrossServerNow() then return end
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local isLocked = playerInfo:getProperty("AccountLocked")
    if isLocked == 1 then return  end
    if not self:isOpen() then return end
    --播放过了
    if not string.isNilOrEmpty(self.guideSelectHero) then return end
    local function start()
        local currentSceneId = SceneController:call("getCurrentSceneId")
        if currentSceneId ~= SCENE_ID_MAIN then
            if currentSceneId == SCENE_ID_WORLD then
                WorldController:call("getInstance"):setProperty("beHasWorldBackData", true)
            end
            
            local world = WorldMapView:call("instance")
            if world then
                world:call("leaveWorld")
            else
                SceneController:call("gotoScene", SCENE_ID_MAIN)
            end
        end
        PopupViewController:call("removeAllPopupView")
    end
    DataController.TimeEventController:addTimeListener({
        key = "BattleBookStartGuide",
        time = getTimeStamp() + 3,
        _callBack = start,
    })
    
end
function BattleBookCtl:isOpen( ... )
   
   -- if DynamicResourceController2:call("checkDynamicResource", "BattleBook_face") == false then return end
    if isFunOpenByKey("tactics_book_open") == false then return end
    local openLv = self:getConfig():getOpenLevel()
    if FunBuildController:call("getMainCityLv")  < openLv then
        return false
    end
    return true
end
function BattleBookCtl:isWearZhenFaOpen()
    return self:isOpen() and isFunOpenByKey("tactics_book_put_on") 
end
function BattleBookCtl:showPopView()
    local view = Drequire("game.BattleBook.BattleBookMainView"):create()
    PopupViewController:call("addPopupInView", view)
end
function BattleBookCtl:fireCommonEvent(dict, newKey)
	if newKey == "isWearZhenFaOpen" then
        if dict then
            local status = self:isWearZhenFaOpen()
            dict:setObject(CCBool:create(status), "isOpen")
        end
	end
end
function BattleBookCtl:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end
function BattleBookCtl:purge()
    _BattleBookInstance = nil
end

--单本战技书战力
function BattleBookCtl:getSingleTacticsBookPower(id, level)
	local summary = PowerCtrl:getInstance():getSummary("SingleTacticsBook")
	local power = summary:summaryPower(id, level)
	return power
end

--战技书战力（也是单本，以后放弃使用）
function BattleBookCtl:getTacticsBookPower(id, level)
	local summary = PowerCtrl:getInstance():getSummary("WithHero_TacticsBook")
	local power = summary:summaryPower(id, level)
	return power
end

-- --判断是不是已经选中的
function BattleBookCtl:checkDefaultBook(bookUuid,wearFrom,heroId)

      local bookInfo = self:getBookInfoByUuid(bookUuid)
       
      if bookInfo.onType == BattleBookConst.WEARTYPE.NOT then
          return  false 
      end 
 
      if wearFrom == BattleBookConst.WEARTYPE_ORIGIN.HERO and bookInfo.onType == BattleBookConst.WEARTYPE.HERO then 
          return bookInfo.on == heroId
      elseif  wearFrom == BattleBookConst.WEARTYPE_ORIGIN.DEF_CITY and bookInfo.onType == BattleBookConst.WEARTYPE.ZHENFA then 
           return   bookInfo.state == "1"  
      elseif  wearFrom == BattleBookConst.WEARTYPE_ORIGIN.MARCH and bookInfo.onType == BattleBookConst.WEARTYPE.ZHENFA then 
            return   bookInfo.state == "2"  
      end 
end 
function BattleBookCtl:setChangeBookUI(bookUuid,armNode,wearNode)

   
    local bookInfo = self:getBookInfoByUuid(bookUuid )
    CCLoadSprite:call("loadDynamicResourceByName", "BattleBook_face")

    if armNode then 
        armNode:removeAllChildren()
         local armyIcon = self:getAymyIconByType(bookInfo.armyType)
            local armSprite = CCLoadSprite:call("createSprite",armyIcon..".png")
            -- armSprite:setScale(0.65)
            armNode:addChild(armSprite)
    end 
    
    CCLoadSprite:call("loadDynamicResourceByName", "HeroTag_face")

    if  (not wearNode) then 
        return 
    end 
    if bookInfo.onType == BattleBookConst.WEARTYPE.NOT then 
        wearNode:setVisible(false)
        return 
    end 
    
    wearNode:removeAllChildren()
    local bg_spr = CCLoadSprite:call("createSprite","icon_bg01.png")
    wearNode:addChild(bg_spr)
     local wearName = ""
     local scale = 1
     if bookInfo.onType == BattleBookConst.WEARTYPE.HERO then
            --英雄头像
            local heroInfo = HeroManager.getHeroInfoById(bookInfo.on)
            if not heroInfo  then
                return
            end
            wearName = HeroManager.getHeroHeadPicName(heroInfo.id)
            scale = 0.65

    elseif bookInfo.onType == BattleBookConst.WEARTYPE.ZHENFA  then
          --  uiparam.sprWear:setVisible(bookInfo.state == "2")
           if  bookInfo.state == "1" then 
            wearName = "icon_shoucheng00.png"
           elseif  bookInfo.state == "2" then 
              wearName = "icon_chuzhan00.png"
           else 
            wearNode:setVisible(false)
           end  
    else 
         wearNode:setVisible(false)
    end

    local spr = CCLoadSprite:call("createSprite",wearName)
    spr:setScale(scale)
    wearNode:addChild(spr)
end 

function BattleBookCtl:setBookIcon(bookUuid,node)
     local bookInfo = self:getBookInfoByUuid(bookUuid)
     
     local bg_spr = CCLoadSprite:call("createSprite","icon_bg01.png")
     node:addChild(bg_spr)
     local scale = 1
     if bookInfo.onType == BattleBookConst.WEARTYPE.HERO then
            --英雄头像
            local heroInfo = HeroManager.getHeroInfoById(bookInfo.on)
            if not heroInfo  then
                return
            end
            wearName = HeroManager.getHeroHeadPicName(heroInfo.id)
            scale = 0.65

    elseif bookInfo.onType == BattleBookConst.WEARTYPE.ZHENFA  then
          --  uiparam.sprWear:setVisible(bookInfo.state == "2")
           if  bookInfo.state == "1" then 
            wearName = "icon_shoucheng00.png"
           elseif  bookInfo.state == "2" then 
              wearName = "icon_chuzhan00.png"
           end  
    end

    local spr = CCLoadSprite:call("createSprite",wearName)
    spr:setScale(scale)
    node:addChild(spr)
end 
return BattleBookCtl
