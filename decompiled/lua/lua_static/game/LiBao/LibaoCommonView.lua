local AdCellSize = cc.size(640, 570)
local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
local LibaoCommonView = class("LibaoCommonView", function()
    return CCTableViewCell:new()
end)

local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
local LibaoGroupShowView = require("game.LiBao.LibaoGroupShowView")

-- showType 0:不显示下方逻辑，1:显示下方相信信息， 2:瀑布流方式礼包显示
function LibaoCommonView:create(param)
    -- -- dump(param, " LibaoCommonView is ~~~~~~~ create ~~~",10)
    self.m_param = param
    if param and param.itemData then
        self.libaoId = param.itemData.id
        LibaoLocalizationController:parseBgSetting(param.itemData.id, param.itemData.para8)
    end
    CCLoadSprite:call("loadDynamicResourceByName", "libao_face")
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 8, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/Lua_GoldAdCommonCellUp.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        -- print("LibaoCommonView loadccb Lua_GoldAdCommonCell error")
        return false
    end
    self.viewSize = param.viewSize or AdCellSize
    self.showType = param.showType or 0
    if param.m_canBuy ~= nil then
        self.m_canBuy = param.m_canBuy
    end
    if param.m_buyCheck ~= nil then
        self.m_buyCheck = param.m_buyCheck
    end

    local offset = 0
    self:setContentSize(self.viewSize)
    if self.showType == 1 and CCCommonUtilsForLua:call("checkBeIphoneX") then
        offset = Cocos_iPhoneXBottomSpace
        self.viewSize = cc.size(self.viewSize.width, self.viewSize.height - offset)
    end
    self.offsetForPhoneX = offset

    self:addChild(nodeccb)
    nodeccb:setPosition(cc.p(self.viewSize.width*0.5, self.viewSize.height + self.offsetForPhoneX))
    self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"

    if CCCommonUtilsForLua:isFunOpenByKey("pack_percentage") then
        self.m_percentNode:setVisible(true)
        if self.showType ~= 0 then
            self.m_percentNode:setPositionY(self.m_percentNode:getPositionY() + 27)
        end
    else
        self.m_percentNode:setVisible(false)
    end

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    
    if self.showType ~= 0 then
        self.m_downBaseNode:setVisible(true)
        self.m_upBuyNode:setVisible(false)
        self:initDownNodeInfo()
    else
        self.m_downBaseNode:setVisible(false)
    end

    self:refresh(param)
    --初始化界面
    return self
end

function LibaoCommonView:refresh(param)
    self.m_buyTargetItemId = nil
    if param then
        self.itemData = param.itemData
        if param.m_canBuy ~= nil then
            self.m_canBuy = param.m_canBuy
        end
        self.m_buyTargetItemId = param.buyTargetItemId
    end
    if param and param.itemData then
        self.libaoId = param.itemData.id
        LibaoLocalizationController:parseBgSetting(param.itemData.id, param.itemData.para8)
    end
    
    local itemData = self.itemData

    self.m_costBtn:setVisible(true)
    self.m_percentNode:setVisible(true)
    self.m_titleSpr:removeAllChildren()
    if itemData.id == - 1 then
        -- 走默认界面
        self.m_baseInfoNode:setVisible(false)
        local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_morentu.png")
        self.m_titleSpr:setSpriteFrame(frame)
        self.m_costBtn:setVisible(false)
        self.m_titleLabel:setString(getLang(itemData.name))
        self.m_percentNode:setVisible(false)
    else
        -- 名称
        self.m_titleLabel:setString(getLang(itemData.name))
        
        self.m_baseInfoNode:setVisible(true)
        -- 获得金币
        self.m_getGoldNumText:setString(itemData.gold_doller)

        -- 限购一次
        if itemData.popup_image ~= "envelope_gift" then
            self.m_desLabel:setVisible(true)
            self.m_desLabel:setString(getLang("101237"))
        else
            self.m_desLabel:setVisible(false)
        end

        self:updateLibaoTime()

        -- 支付价格
        local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
        self.m_newPriceLabel:setString(newPrice)

        local popImg = itemData.popup_image
        -- 背景图
        local curLanguage = LocalController:call("getLanguageFileName")
        if curLanguage == "zh_CN" then
            curLanguage = "CN"
        elseif curLanguage == "zh_TW" then
            curLanguage = "TW"
        else
            curLanguage = string.upper(curLanguage)
        end

        local frame
        if curLanguage then
            local cfg_file = self.rootPath .. "/resources/"..popImg.."_localize.lua"--"LiBao_sh_test.lua"--
            local localizeList = nil
            if cc.FileUtils:getInstance():isFileExist(cfg_file) then
                localizeList = require("resources/"..popImg.."_localize.lua")
            end
            if localizeList then
                if localizeList[curLanguage] then
                    loadLuaResource(self.rootPath .. "/resources/"..popImg.."_localize".. localizeList[curLanguage] ..".plist")
                    frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_localize"..localizeList[curLanguage]..".png")
                end
            else
                loadLuaResource(self.rootPath .. "/resources/"..popImg.."_localize.plist")
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_view_v4.jpg")
                if frame == nil then
                    frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_view_v4.png")
                end
            end
        end

        if not frame then
            loadLuaResource(self.rootPath .. "/resources/"..popImg..".plist")
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_view_v4.jpg");
            if nil == frame then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_view_v4.png");
            end
        end

        if not frame then
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("lbv4_morentu.png")
        end

        if not frame then
            -- 再为空取默认图片
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_morentu.png")
        end

        self.m_titleSpr:setSpriteFrame(frame)

        if itemData.para6 and itemData.para6 ~= "" then
            -- itemData.para6 = "face_sd_out,320,130,0.85|Wings_sd_face,320,130,0.85|Nameplate_10_face,420,230,0.5|march_santaclaus_face,0,0,0.5,520,330,13"
            local avatarTbl = string.split(itemData.para6, "|")
            -- -- dump(itemData.para6,"itemData.para6")
            for i, avatarInfo in pairs(avatarTbl) do
                if avatarInfo ~= "" then
                    local tbl = string.split(avatarInfo, ",")
                    if tbl[1] ~= "" then
                        local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(tbl[1],tbl)
                        self.m_titleSpr:addChild(avatarShow)
                        if tbl[2] then
                            avatarShow:setPositionX(tonumber(tbl[2]))
                        end
                        if tbl[3] then
                            avatarShow:setPositionY(tonumber(tbl[3]))
                        end
                        if tbl[4] then
                            avatarShow:setScale(tonumber(tbl[4]))
                        end
                    end
                end
            end
        end

        -- 显示折扣比率
        self.m_percentLabel:setString(itemData.percent.."%")
    end

    if itemData.options and self.m_buyTargetItemId and itemData.hasChangeGroup ~= true then
        local index = nil
        for i, v in pairs(itemData.options) do
            local pos = string.find(v, self.m_buyTargetItemId..";")
            if pos ~= nil then
                index = i
                break
            end
        end
        if index then
            LibaoCommonFunc.setGroupIndexById(itemData.id, index)
        end
    end

    if self.showType ~= 0 then
        self:setTableView()
        -- 支付价格
        local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
        self.m_newDownPriceLabel:setString(newPrice)
        self.m_newDownPriceLabel:setVisible( true )

        local oldPrice = LuaController:call("getDollarString", itemData.oldprice, "")
        self.m_oldDownPriceLabel:setString(oldPrice)
        self.m_oldDownPriceLabel:setVisible( true )

        self.m_soleOutSpr:setVisible(itemData.bought)

        local size = self.m_oldPriceSign:getContentSize()
        local lblSize = self.m_oldDownPriceLabel:getContentSize()
        -- self.m_oldPriceSign:setScaleX(lblSize.width/size.width)
        self.m_oldPriceSign:setVisible( true )
        self.m_arrowPic:setVisible( true )

        -- 中间的描述信息
        self.m_upDesLabel:setString(LibaoCommonFunc.getItemLangDes(itemData))

        if itemData.m_stamp == "" then
            self.m_stampNode:setVisible(false)
        else
            self.m_stampNode:setVisible(true)
            self.m_stampNode:removeAllChildren()
            local tbl = string.split(itemData.m_stamp, "|")
            
            for key, stampPath in pairs(tbl) do
                if stampPath ~= "" then
                    local img = CCLoadSprite:call("createSprite", stampPath..".png")
                    self.m_stampNode:addChild(img)
                    img:setPositionY(img:getContentSize().height*0.5)
                end
            end
        end
        self:addTableViewBg()
        self:applyMidLocalization()
    else
        -- 礼包商店暂无展示组合礼包的地就只能再名字上想辙
        if itemData.options then
            local key = LibaoCommonFunc.getGroupIndexById(itemData.id)
            self.m_titleLabel:setString(getLang(itemData.name).."("..getLang("9450000", "#"..key)..")")
        end
    end
    -- self.m_canBuy = self:checkVipStatus(itemData)

    if self.m_canBuy == false then 
        CCCommonUtilsForLua:call("setSpriteGray", self.m_btnSprite, true)
        self.m_costBtn:setEnabled(false)
    else
        CCCommonUtilsForLua:call("setSpriteGray", self.m_btnSprite, false)
        self.m_costBtn:setEnabled(true)
    end
    self:applyLiBaoBgBtnLocalization()
    self:updateLibaoCountInfo()
    self:toggleBuyBtnForFreeLibao(self:isFreeLibao())
    self:handleDiamondBuyButton()
end

--对礼包底部”购买“按钮本地化
function LibaoCommonView:applyLiBaoBgBtnLocalization( )
    -- -- dump("LibaoCommonView:applyLiBaoBgLocation+++")
    if not LibaoLocalizationController:isFuntionOpen() then
        -- dump("jun yu libao bg localiztion is not open4++++")
        return
    end
    local btnPic = LibaoLocalizationController:getBtnBg(self.libaoId)
    if self.m_btnSprite and (btnPic == 'CN_button.png' or btnPic == 'AR_button.png' or btnPic == 'JA_button.png') then
        self.m_btnSprite:setScale(1)
        self.m_btnSprite:setSpriteFrame(CCLoadSprite:call("loadResource", btnPic))
    elseif self.m_btnSprite and (btnPic ~= nil) and (btnPic ~= "") then
        self.m_btnSprite:setScaleX(2.3)
        self.m_btnSprite:setScaleY(1.5)
        self.m_btnSprite:setSpriteFrame(CCLoadSprite:call("loadResource", btnPic))
    elseif self.m_btnSprite then
        self.m_btnSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "Common666_butten_cheng_goumai.png"))
        self.m_btnSprite:setScale(1)
    end
end

--中间信息本地化
function LibaoCommonView:applyMidLocalization()
    -- dump("LibaoCommonView:applyMidLocalization+++")
    if not LibaoLocalizationController:isFuntionOpen() then
        -- dump("jun yu libao bg localiztion is not open mid++++")
        return
    end
    local midPicName = LibaoLocalizationController:getMidPic(self.libaoId)
    -- dump(midPicName, "midPicName+++")
    if not midPicName then 
        if self.m_defaultMidSpr then
            self.m_defaultMidSpr:setVisible(true)
            return
        else
            midPicName = "Gold_Title_gold_new.png"
        end
    end
    if self.m_defaultMidSpr then
        self.m_defaultMidSpr:setVisible(false)
    end
    self.m_sprMidPic:setSpriteFrame(CCLoadSprite:call("getSF", midPicName))

   -- self.m_upDesLabel:setColor(cc.c3b(255,231,120))
    if midPicName == 'JA_slogan.png'  then
  
       self.m_sprMidPic:setScaleX(1)
       self.m_sprMidPic:setScaleY(-1)
       self.m_sprMidPic:setPositionY(- 7)
       self.m_upDesLabel:setDimensions(550, 0)
       --self.m_upDesLabel:setPositionY(-5)

    elseif midPicName == 'CN_slogan.png'  then
        self.m_sprMidPic:setScaleX(1)
        self.m_sprMidPic:setScaleY(-1)
        self.m_sprMidPic:setPositionY(- 7)
        self.m_upDesLabel:setPositionY(0)
        self.m_upDesLabel:setDimensions(530, 0)
    elseif midPicName == 'AR_slogan.png'  then
        self.m_sprMidPic:setScaleX(1)
        self.m_sprMidPic:setScaleY(-1)
        self.m_sprMidPic:setPositionY(- 7)
        self.m_upDesLabel:setPositionY(0)
        self.m_upDesLabel:setDimensions(530, 0)
    else 
        self.m_sprMidPic:setScaleX(1.010)
         self.m_sprMidPic:setScaleY(1.400)
        local r,g,b = LibaoLocalizationController:getMidTxtClr(self.libaoId)
        -- -- dump(r,"midTxtClrr+++");-- dump(g,"midTxtClrg+++");-- dump(b,"midTxtClrb+++")
        if (not r) or (not g) or (not b) then 
            r,g,b = 255,231,120
        end
        self.m_upDesLabel:setColor(cc.c3b(r,g,b))
        self.m_upDesLabel:setDimensions(550, 0)
    end
end

--对礼包底部背景图本地化
function LibaoCommonView:addTableViewBg()
    -- -- dump("LibaoCommonView:addTableViewBg+++")
    if not LibaoLocalizationController:isFuntionOpen() then
        -- dump("jun yu libao bg localiztion is not open3++++")
        return
    end
    if not self.tableViewBgNode then 
        self.tableViewBgNode = cc.Node:create()
        self.m_infolistNode:addChild(self.tableViewBgNode)
    else
        self.tableViewBgNode:removeAllChildren()
    end

    local listViewSize = self.m_infolistNode:getContentSize()
    local picName = LibaoLocalizationController:getMainBg(self.libaoId)
    -- -- dump(picName,"pic+++"..(self.libaoId or ""))

    local frame = CCLoadSprite:call("getSF", picName)
    local downHeight = self.m_nodeBuy:getContentSize().height
    local tblHeight = listViewSize.height
    local tblWidth = listViewSize.width

    if frame then 
        local clipNode = cc.Node:create()
        local spr = cc.Sprite:createWithSpriteFrame(frame)
        spr:setAnchorPoint(0.5,1.0)
        spr:setPosition(cc.p(0, 0))
        if self.showType == 2 then
            local sprSize = spr:getContentSize()
            spr:setScaleY((tblHeight + 144)/sprSize.height)
        elseif picName == 'CN_background.png' then
            local sprSize = spr:getContentSize()
            spr:setScaleY((tblHeight + downHeight + 25) / sprSize.height)
        elseif picName == 'JA_background.png' then
            local sprSize = spr:getContentSize()
            spr:setScaleY((tblHeight + downHeight + 25) / sprSize.height)
        elseif picName == 'AR_background.png' then
            local sprSize = spr:getContentSize()
            spr:setScaleY((tblHeight + downHeight + 30) / sprSize.height)
        end
        clipNode:addChild(spr)
        clipNode:setPosition(cc.p(tblWidth/2, tblHeight))
        self.tableViewBgNode:addChild(clipNode)
    else
        -- dump(picName,"error:jun yu, bg icon is not found,again+++")
        local wallNode = cc.Node:create()
        self.tableViewBgNode:addChild(wallNode)
        wallNode:setPosition(cc.p(tblWidth*0.5, tblHeight))

        local frameBase = CCLoadSprite:call("getSF", "Common666_libao_BG.png")

        local spr = cc.Sprite:createWithSpriteFrame(frameBase)
        local sprSize = spr:getContentSize()

        spr:setAnchorPoint(0.5,1.0)
        spr:setPosition(cc.p(0, 0))
        

        spr:setScaleY((tblHeight + downHeight + 65) / sprSize.height)
       
        wallNode:addChild(spr)
       -- addWrapSprite(wallNode, "Common666_libao_BG.png", (listViewSize.height + downHeight + 30) * 1.5 )
    end
    self:addParticle()
end

function LibaoCommonView:addParticle()
    if self.bottomParticle then
        self.tableViewBgNode:removeChild(self.bottomParticle)
        self.bottomParticle = nil
    end
    local botParNameTbl = LibaoLocalizationController:getBottomParticleName(self.libaoId)
    local botParPosTbl = LibaoLocalizationController:getBottomParticlePos(self.libaoId)
    -- -- dump({botParNameTbl,botParPosTbl},"botParNameTbl,botParPosTbl+++",10)
    if botParNameTbl and #botParNameTbl > 0 then 
        for k, botParName in pairs(botParNameTbl) do
            local particle = ParticleController:call("createParticle", botParName) 
            if particle then 
                particle:setContentSize(cc.size(9999, 9999))
                self.tableViewBgNode:addChild(particle)
                self.bottomParticle = particle
                if botParPosTbl and botParPosTbl[k] then
                    local posTbl = string.split(botParPosTbl[k],',')
                    if posTbl and #posTbl >=2 then
                        local posX = tonumber(posTbl[1])
                        local posY = tonumber(posTbl[2])
                        -- -- dump({posX,posY},"posX,posY+++")
                        if posX~=nil and posY ~= nil then 
                            particle:setPosition(posX,posY)
                        end
                    end
                end
            end
        end
    end
end


-- function LibaoCommonView:checkVipStatus( itemData )
--     if itemData == nil or itemData.para7 == nil then 
--         return true
--     end
--     if tonumber(itemData.show_type) ==  59 then 
--         local para7data  = string.split(itemData.para7,";")
--         if #para7data == 0 or #para7data < 2 then 
--              -- dump(para7data,"LibaoCommonView:checkVipStatus para7data")
--             return true
--         end
       
--         local viplist = string.split(para7data[1],"-")
--         local maxbuy = para7data[3]
--         if tonumber(itemData.buyTimes) >= tonumber(maxbuy) then 
--             self.m_nodeBuy:setVisible(false)
--             self.m_lblAlreadyBuy:setVisible(true)
--             return false
--         end
--         local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
--         local SVIPLevel = playerInfo:getProperty("SVIPLevel")
--         local vipPoints = playerInfo:getProperty("vipPoints")
--         local vipLevel = VipUtil:call("getVipLevel", vipPoints) + SVIPLevel
--         if tonumber(vipLevel) >= tonumber(viplist[1])   then 
--             MyPrint("vipLevel ",vipLevel,"viplist[1]  ",viplist[1])
--             return true 
--         end

--         if tonumber(vipLevel)  < tonumber(viplist[1]) then 
--             return false
--         end
--         return false
--     end
--     MyPrint("LibaoCommonView:checkVipStatus")
--     return true
-- end

function LibaoCommonView:toggleBuyBtnForFreeLibao( isFree )
    if not ModifyLibaoMgrInst:isFreeLibaoOpen() then
        return
    end

    local ui_arr = self.m_toggleFreeUIArr
    if not ui_arr then
        ui_arr = {
            {self.m_oldDownPriceLabel,self.m_newDownPriceLabel,
            self.m_oldPriceSign,self.m_arrowPic},
            {self.m_lblAlreadyBuy}
        }
        self.m_toggleFreeUIArr = ui_arr
    end

    local idx = isFree and 2 or 1
    for i,v in ipairs(ui_arr) do
        local show_f = i == idx
        for _,v1 in ipairs(v) do
            v1:setVisible(show_f)
        end
    end

    if isFree then
        self.m_lblAlreadyBuy:setString(getLang("9000054"))
    end
end

function LibaoCommonView:showBuyInfo( )
    local itemData = self.itemData
     if tonumber(itemData.show_type) ==  59 then 
        local para7data  = string.split(itemData.para7,";")
        if #para7data == 0 or #para7data < 2 then 
            return true
        end
        local text = _lang("9440308")
        local viplist = string.split(para7data[1],"-")
        local maxbuy = para7data[3]

        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local SVIPLevel = playerInfo:getProperty("SVIPLevel")
        local vipPoints = playerInfo:getProperty("vipPoints")
        local vipLevel = VipUtil:call("getVipLevel", vipPoints) + SVIPLevel
        if tonumber(itemData.buyTimes) >= tonumber(maxbuy) then 
            text = _lang("9440308")
        end

        if tonumber(vipLevel)  < tonumber(viplist[1]) then 
            text = _lang("9440305")
        end

        local function confirmFunc()
            --打开VIP
            local vipView = Drequire("game.Vip.VipDetailView"):create()
            PopupViewController:addPopupInView(vipView)
        end
        YesNoDialog:show(text, confirmFunc)
    end
end

function LibaoCommonView:getLibaoEndTimeStamp(  )
    return self.itemData["end"]
end

function LibaoCommonView:getLibaoLeftTime(  )
    local curTime = self.itemData.serverTimeFlag and utils.timeNow(  ) or getWorldTime()
    local lastTime = 0
    local te = self:getLibaoEndTimeStamp()
    if self.itemData.time > 0 and not self.m_redirectGetEndTimeFlag then
        local gapTime = te - curTime
        local count = math.floor(gapTime/(self.itemData.time*3600))
        lastTime = te - self.itemData.time*3600*count - curTime
    else
        lastTime = te - curTime
    end
    if lastTime < 0 then
        lastTime = 0
    end
    return lastTime
end

-- 更新礼包显示时间
function LibaoCommonView:updateLibaoTime()
    local lastTime = self:getLibaoLeftTime()
    self.m_timeLabel:setString(format_time(lastTime))
end

function LibaoCommonView:update()
    if self.itemData.id ~= - 1 then
        self:updateLibaoTime()
    end
end

function LibaoCommonView:isFreeLibao(  )
    return ModifyLibaoMgrInst:isFreeLibaoOpen() and
    self.m_param and self.m_param.itemData and self.m_param.itemData.m_freeFlag

end

function LibaoCommonView:handleClickTopSmallBuyBtn()
    if ModifyLibaoMgrInst:isOpen() then
        ModifyLibaoMgrInst:recPayPageIndex(self.m_param.index + 1)
        self:buyLiBao(self.itemData.id, 1)
        return
    end

    if self.itemData.id ~= - 1 then
        local needRemoveMarkView = LiBaoController.getInstance():getIsNeedRemoveMarkView()
        if needRemoveMarkView then 
            LiBaoController.getInstance():doRemoveViewNeedDel()
            LiBaoController.getInstance():setIsNeedRemoveMarkView(false)
        else
            -- PopupViewController:call("getInstance"):call("removeAllPopupView")
        end
        LiBaoController.getInstance():callPayment(self.itemData.id, 1)
        ModifyLibaoMgrInst:recPayPageIndex(self.m_param.index + 1)
    end
end

function LibaoCommonView:getTopLittleBuyBtnHandler(  )
    return {
        require("game.LiBao.MonthCard.MonthCardController").getInstance(),
    }
end

-- 上方小的购买按钮
function LibaoCommonView:onClickCostBtn()

    local tFunc = handler(self,self.handleClickTopSmallBuyBtn)
    for k,v in pairs(self:getTopLittleBuyBtnHandler()) do
        cclog("LibaoCommonView:onClickCostBtn,,, %s",tostring(v))
        if v.libaoBuySecondNotice and v:libaoBuySecondNotice(self.itemData.id,tFunc) then
            return
        end
    end

    self:handleClickTopSmallBuyBtn()
end

function LibaoCommonView:onClickSub()
    LiBaoController.getInstance():subCurLiBaoCount(self.itemData)
    self:updateLibaoCountInfo()
end

function LibaoCommonView:onClickAdd()
    LiBaoController.getInstance():addCurLiBaoCount(self.itemData)
    self:updateLibaoCountInfo()
end

function LibaoCommonView:updateLibaoCountInfo()
    -- dump("LibaoCommonView:updateLibaoCountInfo+++")
    if not self.m_libaoCountX then
        return
    end
    local isCanBuyMore = LiBaoController.getInstance():isCanBuyMoreThan1(self.itemData)
    local maxCount = LiBaoController.getInstance():getLiBaoMaxCount(self.itemData)
    if not isCanBuyMore or maxCount == 1 then
        if self.m_nodeItemCount then  
            -- dump(maxCount,"can not buy more than one+++")
            self.m_nodeItemCount:setVisible(false)
        end
        return
    end
    local count = LiBaoController.getInstance():getCurLiBaoCount(self.itemData)
    self.m_libaoCountX:removeAllChildren()
    local starLabel = cc.LabelBMFont:create("x"..count, "pve_fnt_boss.fnt")
    self.m_libaoCountX:addChild(starLabel)
    self.m_nodeItemCount:setVisible(true)
end

function LibaoCommonView:buyLiBao(libaoId, libaoIndex)
    local isCanBuyMore = LiBaoController.getInstance():isCanBuyMoreThan1(self.itemData)
    if isCanBuyMore then 
        local libaoCount = LiBaoController.getInstance():getCurLiBaoCount(self.itemData)
        -- dump(libaoCount, "self.libaoCount+++",10)
        LiBaoController.getInstance():callPaymentEx(libaoId, libaoCount, libaoIndex)
    else
        LiBaoController.getInstance():callPayment(libaoId, libaoIndex)
    end
end

function LibaoCommonView:onPay()
    if self:isFreeLibao() then
        -- cclog("use free libao ")
        ModifyLibaoMgrInst:requestUseFreeLibao()
        return
    end

    if self.m_canBuy == false or 
        (self.m_buyCheck and self.m_buyCheck(self.itemData) == false)
        then
        return 
    end
    if self.itemData.id ~= - 1 then
        -- -- dump(self.itemData, "buy++++++",10)
        if self.m_param.index then
            ModifyLibaoMgrInst:recPayPageIndex(self.m_param.index + 1)
        end
        self:buyLiBao(self.itemData.id, 2)
    end
end 

function LibaoCommonView:onClickCommonCostBtn()

    if self.m_param and self.m_param.itemData and LiBaoController.getInstance():IsLibaoByIpCountry(self.m_param.itemData.para4) then
        local callback = function()
            self:onPay()
        end
        local view = Drequire("game.LiBao.libaoPaymentSelectView"):create(callback)
        PopupViewController:addPopupView(view)
    else 
        self:onPay()
    end 
    
end

function LibaoCommonView:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    registerScriptObserver(self, self.getLuaPackDown, msg_lua_pack_down)

    registerScriptObserver(self, self.refresh, GOLDEXCHANGE_SHOW_REFRESH)
    self:updateLibaoCountInfo()
end

function LibaoCommonView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    unregisterScriptObserver(self, msg_lua_pack_down)
    unregisterScriptObserver(self, GOLDEXCHANGE_SHOW_REFRESH)
end

function LibaoCommonView:getLuaPackDown(ref)
    local popImg = ref:getCString()
    -- dump("self.itemData.popImg is: "..tostring(self.itemData.popImg))
    -- dump("LibaoCommonView:getLuaPackDown popImg is: "..popImg)
    if self.itemData.popup_image == popImg then
        self:refresh()
    end
end
---------------------------------------- 下方逻辑处理部分 Start----------------------------------------
function LibaoCommonView:initDownNodeInfo()
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/Lua_GoldAdCommonCellDown.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        -- print("LibaoCommonView loadccb Lua_GoldAdCommonCell error")
        return false
    end


    -- self.rootNode = parmas.rootNode
	-- self.hideNodeName = parmas.hideNodeName
	-- self.touchFunc = parmas.touchFunc  --点击逻辑
    
     if self.m_param and self.m_param.itemData then
        if  not LiBaoController.getInstance():IsLibaoByIpCountry(self.m_param.itemData.para4) then
            self.payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = nodeccb,hideNodeName = "m_pNodeBPayRoot",parent = self,fontSize = 36})
        end
     end 
   

    if  self.payButton then 
        self.m_down_nodeccb = self.payButton
        self.payButton:setPosition(cc.p(self.viewSize.width*0.5, self.offsetForPhoneX))
        self:addChild(self.payButton)
    else 
        self.m_down_nodeccb = nodeccb
        self.m_down_nodeccb:setPosition(cc.p(self.viewSize.width*0.5, self.offsetForPhoneX))
        self:addChild(nodeccb)
    end 
   
   
    local downHeight = self.m_nodeBuy:getContentSize().height
   

    if self.showType == 2 then
        -- 瀑布流方式，增加查看更多按钮
        local baseNode = cc.Node:create()
        self.m_nodeBuy:addChild(baseNode)
        baseNode:setPosition(cc.p(320, 130))

        local pic = CCLoadSprite:call("createSprite", "Activities_frame05.png")
        baseNode:addChild(pic)
        local txt = cc.Label:create()
        txt:setString(getLang("115331"))
        txt:setSystemFontSize(22)
        baseNode:addChild(txt)
        local menuItem = cc.ControlButton:create()
        menuItem:setPreferredSize(cc.size(150, 35))
        menuItem:setEnabled(true)
        menuItem:addHandleOfControlEvent(function(eventName,sender)
            self:onTouchMoreBtn()
        end, CCControlEventTouchUpInside)
        baseNode:addChild(menuItem)

        downHeight = downHeight + 56
    end

    local listHeight = self.viewSize.height + self.m_infolistNode:getPositionY() - AdCellSize.height - downHeight
    self.m_infolistNode:setContentSize(cc.size(self.viewSize.width, listHeight))
    self:addTableViewBg()
    self:applyMidLocalization()
    local img = CCLoadSprite:call("createScale9Sprite", "Hospital_an.png")
    img:setContentSize(cc.size(self.viewSize.width, listHeight))
    img:setPosition(cc.p(self.viewSize.width*0.5, listHeight*0.5))
    self.m_infolistNode:addChild(img, -1)

    if self.showType ~= 2 then
        local touchLayer = cc.Layer:create()
        self.m_infolistNode:addChild(touchLayer, -1)
        touchLayer:setContentSize(cc.size(self.viewSize.width, listHeight))
        touchLayer:setPosition(cc.p(self.viewSize.width*0.5, listHeight*0.5))

        local function onTouch(eventType, x, y)  
            if eventType == "began" then  
                -- 只为了吞消息，避免上下滑动时还左右滑动。。
                return self:onTouchBegan(x, y)
            end
        end
        touchLayer:setTouchEnabled(true)
        touchLayer:registerScriptTouchHandler(onTouch)
        touchLayer:setSwallowsTouches(true)
        self.m_touchLayer = touchLayer
    end
end

function LibaoCommonView:onTouchBegan(x, y)
    -- dump("LibaoCommonView:onTouchBegan ~~~~~~")
    if touchInside(self.m_infolistNode, x, y) 
        or (self.m_nodeItemCount and touchInside(self.m_nodeItemCount, x, y)) then
        return true
    end
end

--itemCell
local itemCell = class("itemCell", function()
    return CCTableViewCell:new()
end)

LibaoCommonView.itemCellClass = itemCell
local itemCellSize = cc.size(640, 90)
function itemCell:create(param, libaoId)
    -- package.loaded["game.LiBao.LuaGoldExchangeCommonCell"] = nil
    -- local cell = require("game.LiBao.LuaGoldExchangeCommonCell").new(param)
    -- self:addChild(cell)
    -- self.cell = cell
    self.m_nodePool = {}
    self.libaoId = libaoId
    self:refresh(param)
    registerNodeEventHandler(self)
    return self
end

local groupBtnHeight = 80

function itemCell:onCleanup()
    if self.cell then
        local cellType = self.cell.cellType or "common"
        if cellType == 100 then
            self.cell:removeFromParentAndCleanup(false)
        elseif cellType == 10 then
            self.cell:removeFromParentAndCleanup(false)
        else
            LiBaoController.getInstance():releaseCellToFactory(self.cell)
            self.cell:removeFromParentAndCleanup(false)
        end
        self.cell = nil
    end
end

function itemCell:getCellNode(cellType,create_func)
    local nodePool = self.m_nodePool[cellType]
    if not nodePool then
        nodePool = utils.getExtendClass("nodePool"):create(self,create_func)
        self.m_nodePool[cellType] = nodePool
    end
    return nodePool:getFromPool()
end

function itemCell:releaseCellNode(cellType,tn)
    local nodePool = self.m_nodePool[cellType]
    if table.isNilOrEmpty(nodePool) then
        return
    end
    nodePool:_releaseToPool(tn)
end

function itemCell:createType100()
    local baseNode = cc.Node:create()
    -- self.cell = baseNode
    -- self:addChild(baseNode)
    baseNode:setPosition(cc.p(itemCellSize.width*0.5, groupBtnHeight*0.5))
    -- 更多组合按钮
    local groupMoreBtn = LibaoGroupShowView.createGetMoreGroupBtn(0)
    baseNode:addChild(groupMoreBtn)
    groupMoreBtn:setEnabled(true)
    groupMoreBtn:addHandleOfControlEvent(function(eventName,sender)
        local path = "game.LiBao.LibaoGroupMoreListView"
        local groupMoreView = Drequire(path):create(self.itemData.itemData)
        PopupViewController:addPopupView(groupMoreView)
    end, CCControlEventTouchUpInside)
    CCCommonUtilsForLua:call("setButtonTitle", groupMoreBtn, getLang("9450001"))

    -- FAQ按钮
    local FAQBtn = cc.ControlButton:create()
    FAQBtn:setPreferredSize(cc.size(70, 70))
    local tmpNode = cc.Node:create()
    baseNode:addChild(tmpNode)
    tmpNode:addChild(FAQBtn)
    tmpNode:setScale(0.75)
    tmpNode:setPositionX(itemCellSize.width*0.5 - 40)

    FAQBtn:setEnabled(true)
    CCCommonUtilsForLua:call("setButtonSprite", FAQBtn, "btn_Lord_information.png")
    -- FAQBtn:setContentSize(cc.size(70, 70))
    FAQBtn:addHandleOfControlEvent(function(eventName,sender)
        -- -- dump("LibaoCommonView:showFAQ ~~~~~~() ")
        LuaController:call("showFAQ","45257")
    end, CCControlEventTouchUpInside)
    return baseNode
end

function itemCell:refresh(param)
    -- -- dump(param,"itemCell:refresh+++",10)
    self.libaoId = param.itemData.id
    self.itemData = param.itemData
    if self.itemData.type == 100 then
        local baseNode = self:createType100()
        self:addChild(baseNode)
        baseNode.cellType = self.itemData.type
        self.cell = baseNode
    elseif self.itemData.type == 10 then
        -- -- dump(param,"self.itemData.type10+++",10)
        for k,v in pairs(self.itemData.groupItemList) do
            v.libaoId = self.itemData.libaoId
        end
        local cell = LibaoGroupShowView.new({
            itemData = self.itemData,
            cellWidth = 600,
            cellHeight = itemCellSize.height,
            showType = 0,
            parentNode = param.parentNode,
        })
        cell.cellType = self.itemData.type
        self:addChild(cell)
        self.cell = cell
        cell:setPositionX(itemCellSize.width*0.5)
        cell:setPositionY(5)
    else
        -- package.loaded["game.LiBao.LuaGoldExchangeCommonCell"] = nil
        local libaoId = self.libaoId
        if self.itemData and self.itemData.libaoId then 
            libaoId = self.itemData.libaoId
        end
        -- dump(param,"LuaGoldExchangeCommonCell param+++",10)
        local cell = LiBaoController.getInstance():getCellFromFactory(param, libaoId, 20)
        cell.cellType = "common"
        cell:setPosition(cc.p(0,0))
        -- Drequire("game.LiBao.LuaGoldExchangeCommonCell").new(param, libaoId)
        self:addChild(cell)
        self.cell = cell
        self.cell:refresh(param)
    end
end

function itemCell.getCellSize(itemData)
    if itemData.type == 10 then
        return cc.size(itemCellSize.width, LibaoGroupShowView.getCellHeight(itemData, itemCellSize.height)+10)
    elseif itemData.type == 100 then
        return cc.size(itemCellSize.width, groupBtnHeight)
    elseif itemData.type == 0 then
        return cc.size(itemCellSize.width, 75)
    else
        return itemCellSize
    end
end

function LibaoCommonView:setTableView()
    self.m_itemListTbl = LibaoCommonFunc.getGoldItemList(self.itemData, true)
    for k,v in pairs(self.m_itemListTbl) do 
        v.libaoId = self.libaoId
    end
    -- -- dump(self.m_itemListTbl, "self.m_itemListTbl is: "..self.libaoId)
    -- local groupHeight = 0
    local listViewSize = self.m_infolistNode:getContentSize()
    listViewSize = cc.size(listViewSize.width, listViewSize.height - 20)
    
    if self.itemData.options then
        -- 存在组合礼包
        local tmpItemData =  self.itemData
        tmpItemData.libaoId = self.libaoId
        table.insert(self.m_itemListTbl, 1, {type = 100, itemData = tmpItemData})
        -- self.m_itemListTbl[]
    --     if not self.groupBaseNode then
    --         local baseNode = cc.Node:create()
    --         self.groupBaseNode = baseNode
    --         self.m_infolistNode:addChild(baseNode)
    --         baseNode:setPosition(cc.p(listViewSize.width*0.5, listViewSize.height - groupBtnHeight*0.5-5))
    --         -- 更多组合按钮
    --         local groupMoreBtn = LibaoGroupShowView.createGetMoreGroupBtn(0)
    --         baseNode:addChild(groupMoreBtn)
    --         groupMoreBtn:setEnabled(true)
    --         groupMoreBtn:addHandleOfControlEvent(function(eventName,sender)
    --             self:onTouchGroupMoreBtn()
    --         end, CCControlEventTouchUpInside)
    --         CCCommonUtilsForLua:call("setButtonTitle", groupMoreBtn, getLang("9450001"))

    --         -- FAQ按钮
    --         local FAQBtn = cc.ControlButton:create()
    --         FAQBtn:setPreferredSize(cc.size(70, 70))
    --         local tmpNode = cc.Node:create()
    --         baseNode:addChild(tmpNode)
    --         tmpNode:addChild(FAQBtn)
    --         tmpNode:setScale(0.75)
    --         tmpNode:setPositionX(listViewSize.width*0.5 -40)

    --         FAQBtn:setEnabled(true)
    --         CCCommonUtilsForLua:call("setButtonSprite", FAQBtn, "btn_Lord_information.png")
    --         -- FAQBtn:setContentSize(cc.size(70, 70))
    --         FAQBtn:addHandleOfControlEvent(function(eventName,sender)
    --             -- dump("LibaoCommonView:showFAQ ~~~~~~() ")
    --             LuaController:call("showFAQ","45257")
    --         end, CCControlEventTouchUpInside)
    --     else
    --         self.groupBaseNode:setVisible(true)
    --     end
    --     -- groupHeight = groupBtnHeight
    --     listViewSize = cc.size(listViewSize.width, listViewSize.height - groupBtnHeight)
    -- else
    --     if self.groupBaseNode then
    --         self.groupBaseNode:setVisible(false)
    --     end
    end

    if self.m_itemListView then
        self.m_itemListView:setViewSize(listViewSize)
        self.m_itemListView:reloadData()
    else
        local function createFunc(index)
            local item = itemCell.new()
            return item:create({
                itemData = self.m_itemListTbl[index + 1],
                parentNode = self.m_infolistNode,
            },self.libaoId)
        end

        local function refreshFunc(cell, index)
            self.m_itemListTbl[index + 1].libaoId = self.libaoId
            cell:refresh({
                itemData = self.m_itemListTbl[index + 1],
                parentNode = self.m_infolistNode,
                })
        end

        local function cellSizeFunc(view, index)
            return itemCell.getCellSize(self.m_itemListTbl[index+1])
        end

        local function _numFunc()
            return #self.m_itemListTbl
        end
        self.m_itemListView = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            numFunc     = _numFunc,
            cellSize    = itemCellSize,
            cellSizeFunc = cellSizeFunc,
        })

        self.m_infolistNode:addChild(self.m_itemListView)
    end

    if self.showType == 2 then
        self.m_itemListView:setTouchEnabled(false)
    end
end

function LibaoCommonView:onTouchGroupMoreBtn()
    -- dump("LibaoCommonView:onTouchGroupMoreBtn() ")
    local path = "game.LiBao.LibaoGroupMoreListView"
    -- package.loaded[path] = nil
    local groupMoreView = require(path):create(self.itemData)
    PopupViewController:addPopupView(groupMoreView)
end

function LibaoCommonView:onTouchMoreBtn()

    local moreView = Drequire("game.LiBao.LuaGoldExchangeMoreListView"):create(self.itemData, false)
    PopupViewController:addPopupView(moreView)
end

function LibaoCommonView:handleDiamondBuyButton(  )
    if table.isNilOrEmpty( self.m_param and self.m_param.itemData ) then
        return
    end

    local itemData = self.m_param.itemData
    local diamond_flag = not string.isNilOrEmpty( itemData.diamondPay ) and not string.isNilOrEmpty( itemData.diamondPayCost )
    if diamond_flag then
        local prev_state = {
            self.m_oldDownPriceLabel,
            self.m_newDownPriceLabel,
            self.m_oldPriceSign,
            self.m_arrowPic,
            self.m_soleOutSpr,
        }
        for _,v in ipairs(prev_state) do
            v:setVisible( false )
        end

        local diamondNode = self:getDiamondNode()
        if diamondNode and self.m_adaptCenterCp then
            diamondNode:setVisible( true )

            self.m_diamondTxt:setString('x' .. (itemData.diamondPayCost or ''))
            self.m_adaptCenterCp:refreshLayout()
        end
    else
        local diamondNode = self.m_diamondNode
        if diamondNode then
            diamondNode:setVisible(false)
        end
    end
end

function LibaoCommonView:getDiamondNode(  )
    local diamondNode = self.m_diamondNode
    if not diamondNode then
        diamondNode = cc.Node:create()
        self.m_nodeBuy:addChild(diamondNode)
        diamondNode:setPositionY( self.m_nodeBuy:getContentSize(  ).height/2 )

        local t_size = self.m_nodeBuy:getContentSize(  )

        diamondSpr = utils.getSafeSprite( "diamond.png", "blankFrame.png" )
        diamondNode:addChild(diamondSpr)
        diamondSpr:setScale(0.65)

        diamondTxt = cc.LabelTTF:create('', "Helvetica", 24)
        diamondNode:addChild(diamondTxt)

        self.m_diamondSpr = diamondSpr
        self.m_diamondTxt = diamondTxt
        self.m_diamondNode = diamondNode

        local pClass = Drequire("utils.arrangeHorrizenCenter")
        self.m_adaptCenterCp = pClass.create(diamondNode,6,t_size.width,2)
    end
    return diamondNode
end

function LibaoCommonView:isDiamondLibao(  )
    if not self.m_param then
        return false
    end

    local itemData = self.m_param.itemData
    if not itemData then
        return false
    end
    local diamond_flag = not string.isNilOrEmpty( itemData.diamondPay ) and not string.isNilOrEmpty( itemData.diamondPayCost )
    return diamond_flag
end


---------------------------------------- 下方逻辑处理部分 Ended----------------------------------------




return LibaoCommonView

