-- 是否有新版本更新提示按钮

local NewLuaVersionTipIcon = class("NewLuaVersionTipIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function NewLuaVersionTipIcon.create(iconSize, contentSize)
    CCLoadSprite:call("loadDynamicResourceByName", "NewLuaTips_face")
    if DynamicResourceController2:call("checkDynamicResource", "NewLuaTips_face") == false then
        DynamicResourceController2:call("bringFront", "NewLuaTips_face")
    end
    if not CCCommonUtilsForLua:isFunOpenByKey("new_lua_ver_tip") then
        return false
    end
    local luaName = GlobalData:call("shared"):getProperty("curDownloadingLuaName")
	if luaName == nil or luaName == "" then
		return false
	end
	local view = NewLuaVersionTipIcon.new(iconSize)
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function NewLuaVersionTipIcon:initView(iconSize, contentSize)
    CCLoadSprite:call("loadDynamicResourceByName", "NewLuaTips_face")
    self.prev99 = 0
	self:setContentSize(iconSize)
    self.luaName = GlobalData:call("shared"):getProperty("curDownloadingLuaName")
    local atlasfile = "sk_LuaVerLoading_face.atlas"
    local jsonfile = "LuaVerLoading.json"
    local anim = utils.createSpineAnimation(atlasfile, jsonfile)
    if anim then
        self:addChild(anim)
        anim:setPosition(cc.p(iconSize.width*0.5, iconSize.height*0.5))
        anim:setAnimation(0, "animation", true)
    end

    local timeNode = cc.Node:create()
    self:addChild(timeNode)
	timeNode:setPosition(cc.p(iconSize.width*0.5, 0))
    local bg = CCLoadSprite:call("createScale9Sprite", "technology_11.png")
	bg:setContentSize(cc.size(136, 24))
	timeNode:addChild(bg)
	local label = cc.Label:createWithSystemFont("66%", "Helvetica", 16, cc.size(0.0,0))
    label:setColor(cc.c3b(255, 255, 255))
	self.processLabel = label
	timeNode:addChild(label)

    self.processNum = GlobalData:call("shared"):getProperty("curDownloadingLuaProcess")
    self.processLabel:setString(self.processNum.."%")
	return true
end


function NewLuaVersionTipIcon:touchEvent()
    if self.processNum < 100 then 
        LuaController:flyHint("", "", getLang("80000377")) --80000377=游戏有更新，请等待
    else
        local YesNoDialog2 = Drequire('game.CommonPopup.YesNoDialog2')
		local view = YesNoDialog2.create(getLang("107527"), getLang("80000376"), function (  ) --80000376=最新资源已更新，重启获得更好体验 
            GameController:call("quitGame")
        end, {oneBtnOK = true})
	 	PopupViewController:addPopupView(view)
    end
end

function NewLuaVersionTipIcon:onSceneChanged(sceneId)
	self:setVisible(sceneId ~= SCENE_ID_WORLD)
end

function NewLuaVersionTipIcon:updateEvent()
    dump("更新进度")
    self.processNum = GlobalData:call("shared"):getProperty("curDownloadingLuaProcess")
    if self.processNum == 99 then 
        self.prev99 = self.prev99 + 1
    end
    if self.prev99 >= 10 then 
        self.processNum = 100
    end
    self.processLabel:setString(self.processNum.."%")
end

return NewLuaVersionTipIcon