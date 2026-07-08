--十大王国 传奇王国界面
local TenKingdomsMainNode = class("TenKingdomsMainNode", cc.Layer)

function TenKingdomsMainNode:ctor(size)
    self.size = size
   
    self.ctrl = require("game.TenKingdoms.TenKingdomsController").getInstance()
   
end
function  TenKingdomsMainNode:create(size)
    local view = TenKingdomsMainNode.new(size)
    Drequire("game.TenKingdoms.TenKingdomsMainNode_ui"):create(view, 0, size)
    if view:initNode() then return view end
end
function TenKingdomsMainNode:initNode()
    CCLoadSprite:call("doResourceByCommonIndex", 307, true)
    -- 适配
    CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_nodeBottom, NODEPOS_X.BOTTOM)
    CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_flowerBtn, NODEPOS_X.BOTTOM)
    self:initParticle()
    self:initBook()
    self:initUI()
    return true
end

function TenKingdomsMainNode:initParticle()
    local tblParticle = 
    {
		"dot_blue",
		"dot_yellow",
    }
    
    local dpath = CCFileUtils:sharedFileUtils():getWritablePath()
    local rootPath = string.join("", dpath, "dresource/")
    for _, v in ipairs(tblParticle) do
        local plistPath = string.join("", rootPath, "skinparticle/", v, ".plist")
        local particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            particle:setPosition(self.size.width / 2, self.size.height / 2)
            self:addChild(particle)
        end
    end
end

function TenKingdomsMainNode:refreshNode()
    for index = 1, 3 do
        self.ui["m_lbScore"..index]:setString(getLang("42600042"))
    end
  
    if self.ctrl.top3Arr then
        local count = #self.ctrl.top3Arr
        for index = 1, count do
            local data = self.ctrl.top3Arr[index]
            local score = atoi(data.score)
           
            local info = data.u_info
            self.ui["m_lbCountry"..index]:setString(getLang("110023", data.sid))
          
            local name =  info.abbr ~= "" and table.concat({"(",info.abbr,")",info.name}) or info.name
            self.ui["m_lbName"..index]:setString(name)
            self.ui["m_lbScore"..index]:setString(getLang("52095507")..CC_CMDITOA(score))
            local pic  =  info.pic and info.pic ~= "" and info.pic or "g044.png"
            local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info.uid, pic, info.picfraId, atoi(info.picVer), 58)
            self.ui["m_nodeHead"..index]:removeAllChildren()
            self.ui["m_nodeHead"..index]:addChild(headIcon)

            -- local body = info.pic .. "_middle.png"
            local body = CCCommonUtilsForLua:call("getGeneralMiddleIcon", info.pic)
            local icon = CCLoadSprite:createSprite(body, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON_MIDDLE)
            CCCommonUtilsForLua:setSpriteMaxSize(icon, 218, true)
            self.ui["m_nodeBody"..index]:removeAllChildren()
            self.ui["m_nodeBody"..index]:addChild(icon)
        end
    end 

    self.ui.m_text1:setString(getLang("52095508").. CC_CMDITOA(self.ctrl.myserver.score))
    self.ui.m_text3:setString(getLang("52095510").. CC_CMDITOA(self.ctrl.selfScore))
    --self.ui.m_text5:setString(getLang("42600065", CC_CMDITOA(self.ctrl.curKnight)))

    if tonumber(self.ctrl.myserver.rank) <= 0 then
        self.ui.m_text2:setString(getLang("52095509").. getLang("42600011"))
    else
        self.ui.m_text2:setString(getLang("52095509").. CC_CMDITOA(self.ctrl.myserver.rank))
    end

    if self.ctrl.selfRank <= 0 then
        self.ui.m_text4:setString(getLang("52095511").. getLang("42600011"))
    else
        self.ui.m_text4:setString(getLang("52095511").. CC_CMDITOA(self.ctrl.selfRank))
    end

  

    ---积分进度进度两个
    for i = 1, 2 do
        local scoreData = self.ctrl.scoreData[i]
        if scoreData then
            local parent = self.ui["m_nodePro"..i]
             local progressBarSize = parent:getContentSize()
             local viewWidth = progressBarSize.width
            
              local progressView =
                 createACommonProgressView(
                 scoreData.award,
                 scoreData.pro,
                 function(one)
                    self.ctrl:reqBoxReward( scoreData.type,one.id)
                 end,
                 viewWidth
             )
             if  progressView then
                 parent:removeAllChildren()
                 progressView:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height * 0.35))
                 parent:addChild(progressView)
             end
         end
        
    end
end

function TenKingdomsMainNode:initSpine()
    local dpath = CCFileUtils:sharedFileUtils():getWritablePath()
    local rootPath = string.join("", dpath, "dresource/")
    
    local skin_file = rootPath .. "sk_jiaren.atlas" 
    local skin_json = rootPath .. "sk_jiaren.json"
    if cc.FileUtils:getInstance():isFileExist(skin_file) 
        and cc.FileUtils:getInstance():isFileExist(skin_json) 
        then
        local spineObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if spineObj then
            spineObj:setAnimation(0, "all", true)
            self.ui.m_spineNode:addChild(spineObj)
        end
    end
end

function TenKingdomsMainNode:initBook()
   ---列王转 技能书
   CCLoadSprite:call("loadDynamicResourceByName", "kings_biography_face")
   self.booktype =  CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel" ,  self.ctrl.actId, "para2")
   --self.booktype = "12"
   self.ui.m_nodeBook:setVisible(self.booktype ~= "")
   if  self.booktype == "" then return end
   local data1 = require("game.activity.KingBiography.KingBiographyController"):getInstance():getBookDetail( self.booktype)
    if not data1 or not data1.data then
        return
    end
    local pic = data1.xml and data1.xml.pic or "Icon_biography_book_10kings"
    self.ui.m_bookPic:setSpriteFrame(CCLoadSprite:call("loadResource", pic .. ".png"))
    --self.ui.m_bookName:setString(getLang(data1.xml and data1.xml.name or ""))
    local params = {}
    params.tblParticles ={"DragonCristal_4_0.plist","DragonCristal_4_1.plist","DragonCristal_4_2.plist"}
    params.tblPositions = {cc.p(0,0), cc.p(0,0), cc.p(0,0)}
    params.isCreateNewParNode = true
    params.scale = 1
    self.ui.m_bookAni:addChild(createParticlesNode(params))
end

function TenKingdomsMainNode:onEnterFrame()
    if not self.ctrl.sendEndTime then return end
    local now = getTimeStamp()
    
    if self.ctrl.sendEndTime > now then
        --self.ui.m_flowerBtn:setEnabled(true)
        self.ui.m_timeText:setString(getLang("52095527", format_time(self.ctrl.sendEndTime - now)))
    else
        --self.ui.m_flowerBtn:setEnabled(false)
        self.ui.m_timeText:setString(getLang("52095529"))
    end
end

function TenKingdomsMainNode:initUI()
   -- dump("override me if necessary")
end



function TenKingdomsMainNode:onEnter()
    self:onEnterFrame()
    self.ctrl:reqData()

    local function update(dt) self:onEnterFrame(dt) end
    self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
    registerScriptObserver(self, self.refreshNode, "TenKingdoms_refresh")
end

function TenKingdomsMainNode:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, "TenKingdoms_refresh")
end

function TenKingdomsMainNode:onClickInfo()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52095540"))
    PopupViewController:addPopupView(view)
end

function TenKingdomsMainNode:onClickSend()
    self.ctrl:openSendView(self.ctrl.myserver.id)
   
end

-- function TenKingdomsMainNode:onClickNo(pSender, event)
--     local tag = pSender:getTag()
--     if tag < 1 or tag > 3 then return end
--     if self.ctrl.top3Arr[tag] then
--         local btn = self.ui["m_btnTOP"..tag]
--         btn:setEnabled(false)
--         self.ctrl:openSendView(self.ctrl.top3Arr[tag].sid,function (tbl)
--             btn:setEnabled(true)
--         end)
--     end
-- end


function TenKingdomsMainNode:onClickBook()
  
  if self.booktype and self.booktype ~= "" then
    local view = Drequire("game.activity.KingBiography.KingBiographyBookView"):create(self.booktype)
    if view then
        PopupViewController:call("addPopupInView", view)
    end
  end
end

function TenKingdomsMainNode:onClickSearch()
    local view = Drequire("game.TenKingdoms.TenKingdomsSearchView"):create()
    PopupViewController:addPopupView(view)
end

return TenKingdomsMainNode
