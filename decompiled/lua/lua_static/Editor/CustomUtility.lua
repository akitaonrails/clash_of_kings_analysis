--@author:MM
--@data:2017.02.28
--@desc:不同项目有可能会有不同实现的类，都抽取放在这里，这里的函数涉及到自定义，所以都采取了大写开头。
--      当前功能：1.加载UI。
--               2.加载资源。
--               3.获得国际化文本。
--               4.设置放大倍率以支持HD资源。（整合到1号里）
--               5.打开窗口UI
--               6.打开全屏UI
--               7.关闭UI自己
--               8.创建粒子/骨骼动画。
--@notice:一些前置声明，也请自定义。

--#pre
local Drequire = Drequire
local Dprint = Dprint
local EditorConfig = Drequire("Editor.EditorConfig")
local type = type
local cc = cc

--#@自定义
local _lang = _lang
local CCLoadSprite = CCLoadSprite
local CCCommonUtilsForLua = CCCommonUtilsForLua
local ParticleController = ParticleController
local iskindof = iskindof

--#class
local CustomUtility = {}

--#function
--加载UI。
--@filePath:ccbi文件的路径，目前在lua里都是全路径，是否要改装再议。
--@uiSelf:加载filePath的ui。
--@owner:uiSelf的owner，即传递进来的业务view。
--@isAutoHd:是否开启自动支持Hd。 新增pad新的适配方式，俩边留空，可以自己处理，粗暴的减少pad界面适配的处理难度, 开启方式为将其配置为1，或者owner.isPadScale在加载loadui前设置为1
--@viewType:本UI的luaview类型，只对PopupBaseView生效，Layer等可忽略。
--@paramTable:可在create某个xxx_ui的时候传入，并在这里进行自定义数据的解析，请务必互相统一格式。
--@return: nodeccb，即节点实体，可以用来获取一些基础属性。
function CustomUtility:LoadUi(filePath, uiSelf, owner, isAutoHd, viewType, paramTable)
    local proxy = cc.CCBProxy:create()
    local ccbiURL = filePath --@可不自定义
    local vecTable = nil
    local conSize = nil
    local viewSize = nil

    if type(paramTable) == "table" then
        --这里兼容之前的viewSize字段。
        if (type(paramTable.width) == "number" and type(paramTable.height) == "number") then
            viewSize = paramTable
            Dprint("LoadUi() paramTable is viewSize! path=" .. filePath)
        --这里是自定义的paramTable。
        else
            Dprint("LoadUi() paramTable is customized! path=" .. filePath)
        end
    end

    local isPad = CCCommonUtilsForLua:isIosAndroidPad()
    if owner and owner.isPad then isPad = owner.isPad end
    local beNewSize = false
    if viewSize then
        conSize = viewSize
    elseif getIsLowView() then
        conSize = cc.size(640, 1136)
    elseif isPad and isAutoHd then
        if ("PopupBaseView" == typeName or "ArcPopupBaseView" == typeName)
            or (owner.isPadScale == 1 
                or (type(isAutoHd) == "number" and isAutoHd == 1))
            then
            conSize = cc.size(640, 1136)
            beNewSize = true
        else
            conSize = cc.size(640, 852)
        end
    end

    local nodeccb = CCBReaderLoad(ccbiURL, proxy, uiSelf, vecTable, conSize)
    if nil == nodeccb then
        Dprint("LoadUi() error! nodeccb is nil! path=" .. filePath)
        return nil
    else
        Dprint("LoadUi() load ccb done~ path=" .. filePath)
    end

    if not uiSelf or not owner then
        -- Dprint("LoadUi() warning! uiSelf or owner is nil! path=" .. filePath)
        return nodeccb
    end
    --设置真实node
    uiSelf.nodeccb = nodeccb
    --装配业务owner
    local typeName = tolua.type(owner)
    if "cc.Layer" == typeName or "cc.Node" == typeName then
        if owner:init() == false then
            Dprint("LoadUi() error! owner as Node/Layer init wrong! path=" .. filePath)
            return nil
        end
    elseif "PopupBaseView" == typeName or "ArcPopupBaseView" == typeName then
        if owner:init(true, viewType) == false then
            Dprint("LoadUi() error! owner as PopupBaseView init wrong! path=" .. filePath)
            return nil
        end
    else --目前有cc.TableViewCell会走到这里。
        -- Dprint("LoadUi() catch other type! typeName=" .. typeName .. ", path=" .. filePath)
    end
    owner:addChild(nodeccb)
    owner:setContentSize(nodeccb:getContentSize())
    --HD科学适配
    if isPad and isAutoHd then
        local scaleSize = 2.4
        if beNewSize then
            local winSize = cc.Director:getInstance():getIFWinSize()
            scaleSize = winSize.height / 1136
            local offset = (winSize.width - (scaleSize * 640))/2
            nodeccb:setScale(scaleSize)
            nodeccb:setAnchorPoint(ccp(0, 0))
            owner:setContentSize(winSize)
            nodeccb:setPosition(ccp(offset, 0))
            scaleSize = 1
        end

        if "PopupBaseView" == typeName or "ArcPopupBaseView" == typeName then
            if type(owner.setIsHDPanel) == "function" then
                owner:setIsHDPanel(true)
                owner:setScale(scaleSize)
            end
        elseif "cc.Layer" == typeName then
            owner:ignoreAnchorPointForPosition(false)
            owner:setAnchorPoint(cc.p(0,0))
            -- owner:setPosition(cc.p(0,0))
            owner:setScale(scaleSize)
        elseif "cc.Node" == typeName then
            -- owner:setPosition(cc.p(0,0))
            owner:setScale(scaleSize)
        else
            -- cc.TableViewCell在设计上不能有isAutoHd，它必须跟随TableView本体的缩放。
        end
    end

    --互相绑定
    uiSelf.owner = owner
    owner.ui = uiSelf
    -- local hello = nodeccb:getContentSize()
    -- Dprint("CustomUtility:LoadUi success! size=", hello.width, hello.height)

    return nodeccb
end

--加载资源。这里使用的common资源的index，编辑器形态则直接添加。
function CustomUtility:DoRes(index, isLoad, isUseCount)
    isUseCount = isUseCount ~= nil and isUseCount or false
    return CCLoadSprite:doResourceByCommonIndex(index, isLoad, isUseCount)
end

--获得国际化文本。编辑器形态暂时用统一文本。
function CustomUtility:GetLang(dialogId, ...)
    return _lang(dialogId)
end

--@deprecated 
--本功能保留接口，但是功能合并到LoadUi里面。
--设置放大倍率。
function CustomUtility:FitHd(uiSelf)
    -- if CCCommonUtilsForLua:isIosAndroidPad() then
    --     if uiSelf.owner then --需要针对owner，而不是nodeccb。
    --         -- uiSelf.owner:setScale(2.4)
    --     end
    -- end
end

--适配marquee的文字方向。
function CustomUtility:FitMarqueeStyle(marquee)
    if not marquee then
        return
    end
    local typeName = tolua.type(owner)
    if "cc.Marquee" ~= typeName then
        return
    end
    local langCode = CCCommonUtilsForLua:call("getLanguage") 
    if "fa" == langCode or "ar" == langCode then
        marquee:setStyle(cc.MARQUEE_STYLE_RIGHT)
    end
end

--开启窗口UI
function CustomUtility:OpenUiInWindow(view)
    PopupViewController:addPopupView(view)
end

--开启全屏UI
function CustomUtility:OpenUiInScreen(view)
    PopupViewController:addPopupInView(view)
end

--关闭自身
function CustomUtility:CloseUi(ui)
    ui.owner:closeSelf()
end

--创建粒子特效。
function CustomUtility:createParticleByTable(ptData)
    -- local pt = ParticleController:call("createParticle", ptData["name"])
    -- ptData["node"]:addChild(pt)
    -- if true == ptData["loop"] then
    --     --
    -- else
    --     pt:setAutoRemoveOnFinish(true)
    -- end
    return self:createParticle(ptData["node"], ptData["name"], ptData["loop"])
end

function CustomUtility:createParticle(parentNode, ptName, isLoop)
    local pt = ParticleController:call("createParticle", ptName)
    parentNode:addChild(pt)
    if (isLoop == false) then
        pt:setAutoRemoveOnFinish(true)
    end
    return pt
end

--创建骨骼动画。
function CustomUtility:createSpineByTable(ptData)
    return self:createSpine(ptData["node"], ptData["json"], ptData["atlas"])
end

--创建骨骼动画。
function CustomUtility:createSpine(parentNode, json, atlas, animation)
    local skAni = IFSkeletonAnimation:call("create", json, atlas)
    Dprint("skAni=", type(skAni), skAni)
    parentNode:addChild(skAni)
    if (string.len(animation) > 0) then
        Dprint("animation=", animation)
        skAni:setAnimation(0, animation, true)
    end
    return skAni
end

return CustomUtility


