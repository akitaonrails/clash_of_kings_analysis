--[[ 
    引导：提示语
    @author: Awen
    @date: 2021-06-07
 ]]
local GuideSpineDialog = class("GuideSpineDialog", function() return PopupBaseView:create() end)

function GuideSpineDialog.create(data)
    local view = GuideSpineDialog.new()
    Drequire("game.guide.GuideSpineDialog_ui"):create(view, 0)
    view:initView(data)
    return view
end

function GuideSpineDialog:initView(data)
    if data then
        local para = data:valueForKey("para"):getCString()
        -- local para = "AngelArmy_face|skinparticle/AngelArmyTraining.json|sk_AngelArmyTraining_face.atlas|1"
        --[[ 
            1: dyres name，若本地资源为空
            2: json
            3: atlas
            4: 是否显示跳过，>0显示
            5: 是否全透明背景，>0全透明
         ]]
        local paraList = string.split(para, "|")
        local resDy = paraList[1]
        local isLocalRes = string.isNilOrEmpty(resDy)
        if isLocalRes or DynamicResourceController2:call("checkDynamicResource", resDy) then
            self.ui.m_nodeSkip:setVisible(atoi(paraList[4]) > 0)
            if atoi(paraList[5]) > 0 then
                self:call("setModelLayerOpacity", 0)
            end
            local json = paraList[2]
            local atlas = paraList[3]

            if isLocalRes == false then
                local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
                json = rootPath .. json
                atlas = rootPath .. atlas
            end
            if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
			    local animObj = IFSkeletonAnimation:call("create", json, atlas)
                if animObj then
                    local function CallBack(event)
                        self:onClickBtnSkip()
                    end
                    animObj:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
                    animObj:setAnimation(0, "animation", false)
                    self.ui.m_nodeSpine:addChild(animObj)
                end
            end
        else
            CCLoadSprite:call("loadDynamicResourceByName", resDy)
        end
    end
    self:onClickBtnSkip()
end

function GuideSpineDialog:onEnter()
    CCCommonUtilsForLua:call("setHardExitEnabled" , false)
end

function GuideSpineDialog:onClickBtnSkip()
    self:closeSelf()
end

return GuideSpineDialog