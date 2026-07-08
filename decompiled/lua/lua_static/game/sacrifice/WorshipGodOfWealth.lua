-- @Author: cjh
-- @Desc:   迎财神
-- @Note:   None






local WorshipGodOfWealth = class("WorshipGodOfWealth", function( )
    return PopupBaseView:create()
 end)

 WorshipGodOfWealth.animationObj=nil


 function WorshipGodOfWealth:create()
     local view = WorshipGodOfWealth.new()
     CCLoadSprite:call("loadDynamicResourceByName", "NewYearMain_face")
     utils.getExtendClass( "Template_ui" ):create(view,"WorshipGodOfWealth.ccbi",0,nil,true,{'onClickBtnCall','onClickBtnSacrifice','onClickTip'})
     if view:initView() then return view end
 end

function WorshipGodOfWealth:ctor()

end

function WorshipGodOfWealth:onEnter()
    UIComponent:call("showPopupView", 1)
    self.ui.m_titleTxt:setString(getLang("52575119"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCall, getLang(52575120))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSacrifice, getLang(52575121))
end

function WorshipGodOfWealth:initView()

    self.tblData = {}
    
    self.ui.m_titleLabel:setString(getLang("52575171"))
    --self.ui.m_titleLabel:setVisible(false)
    self:updateStateUI(false)
    utils.requestServer("worshipGodOfWealth.data", nil, nil, function ( tbl )
        -- local tbl = dictToLuaTable(tbl)
        self.tblData = {
            isWorship = tbl.isWorship == "0",--1是已参拜，0是未参拜
            multiple = tbl.multiple
        } 
         self.ui.m_btnCall:setVisible(self.tblData.isWorship)
         self.ui.m_btnSacrifice:setVisible(not self.tblData.isWorship)

        if not self.tblData.isWorship then 
            self:initAction()
        end 
       
    end )
    
  
   return true
end


function  WorshipGodOfWealth:initAction()
    -- body
    local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
    local json = dpath .. "nyf_baicaishen.json"
    local atlas = dpath .. "sk_nyf_baicaishen.atlas"
    local animationName = "stop"
    local aniScale = 1.0
    self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
    if nil ~= self.animationObj then
        self.animationObj:setToSetupPose()
        self.animationObj:setAnimation(0, animationName, true)
        self.ui.m_animNode:addChild(self.animationObj)
    end

    self:updateStateUI(true)
end

function WorshipGodOfWealth:updateStateUI(flag)
    self.ui.m_titleLabel:setVisible(flag)
    self.ui.m_pLableBg:setVisible(flag)
    self.ui.m_pImge20:setVisible(flag)
end 


function  WorshipGodOfWealth:playAction()
    
    local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
    local json = dpath .. "nyf_baicaishen.json"
    local atlas = dpath .. "sk_nyf_baicaishen.atlas"
    local animationName = "dj"
    local aniScale = 1.0
    self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
    if nil ~= self.animationObj then
        self.animationObj:setToSetupPose()
        self.animationObj:setAnimation(0, animationName, false)
        self.ui.m_animNode:addChild(self.animationObj)
    end
    
    self.ui.m_titleLabel:setOpacity(0)
    self.ui.m_titleLabel:setVisible(true)
    local fade_in = cc.FadeIn:create(0.55)
    local delay = cc.DelayTime:create(1.5)
    self.ui.m_titleLabel:runAction(cc.Sequence:create(delay,fade_in))
   
end 


function WorshipGodOfWealth:onClickTip()
   -- LuaController:call("showFAQ","45330")
    local tbl = {}
    tbl["content"] = getLang("52575175")
    tbl["title"] = getLang("108730")
    local view = Drequire("game.CommonPopup.CommonPopView"):create(tbl)
    PopupViewController:addPopupView(view)
	UIComponent:call("showPopupView", 1)
end 
function WorshipGodOfWealth:onClickBtnCall()

    if self.tblData.isWorship == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52575173"))
        return
    end
   

    utils.requestServer("worshipGodOfWealth.worship", nil, nil, function ( tbl )
        -- local tbl = dictToLuaTable(tbl)
        if tbl.worshipResult == "1" then
            self.tblData.isWorship = false
            self.ui.m_btnCall:setVisible(self.tblData.isWorship)
            self.ui.m_btnSacrifice:setVisible(not self.tblData.isWorship)
            self:playAction() -- --服务器打点id
            
            local sserverId = PlayerInfoController:getSelfServerId()
            LogController:sendBiEvent("SFworship", {serverId = sserverId, uid = PlayerInfoController:getUid(), time=getTimeStamp()})
        end
    end )
    
    
   
end

function WorshipGodOfWealth:onClickBtnSacrifice()
    --服务器id
    if self.tblData.isWorship  then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52575172"))
        return
    end
     
    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_SACRIFICE)
    local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)

    if not buildInfo then
        -- body
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52575174"))
        return
    end
    local sserverId = PlayerInfoController:getSelfServerId()
    LogController:sendBiEvent("SFwish", {serverId = sserverId, uid = PlayerInfoController:getUid(), time=getTimeStamp()})
    
    --self:call("closeSelf")

    local SacrificePopUpView = Drequire("game.sacrifice.SacrificePopUpView")
    local view = SacrificePopUpView:create()
    PopupViewController:addPopupInView(view)
    
end

return WorshipGodOfWealth