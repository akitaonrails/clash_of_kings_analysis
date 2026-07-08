function loadLuaResource(path)
	--print "function loadLuaResource(path)"
	if (nil ~=path) then
		cc.SpriteFrameCache:getInstance():addSpriteFrames(path)
    end
end
function releaseLuaResource(path)
	--print "function releaseLuaResource(path)"
	
	if(nil ~= path) then
		local plistPath = path .. ".plist"
		cc.SpriteFrameCache:getInstance():removeSpriteFramesFromFile(plistPath)
		local texturePath = path .. ".pvr.ccz"
		local texture  = cc.Director:getInstance():getTextureCache():getTextureForKey(texturePath)
        if(nil ~= texture) then
            cc.Director:getInstance():getTextureCache():removeTextureForKey(texturePath)
        end
	end
end
function releaseLuaResourceForAndroid(path,res)
	--print "function releaseLuaResource(path)"
	
	if(nil ~= path) then
		local plistPath = path .. res .. ".plist"
		cc.SpriteFrameCache:getInstance():removeSpriteFramesFromFile(plistPath)
		local texturePath = path .. "_alpha_" .. res .. "_alpha.pkm"
		local texture  = cc.Director:getInstance():getTextureCache():getTextureForKey(texturePath)
        if(nil ~= texture) then
            cc.Director:getInstance():getTextureCache():removeTextureForKey(texturePath)
        end
        local texturePath1 = path .. "_alpha_" .. res .. ".pkm"
		local texture1  = cc.Director:getInstance():getTextureCache():getTextureForKey(texturePath1)
        if(nil ~= texture1) then
            cc.Director:getInstance():getTextureCache():removeTextureForKey(texturePath1)
        end
	end
end
function loadCommonResource(index,isLoad)
	--print "function loadCommonResource(index,isLoad)"
	-- LuaController:doResourceByCommonIndex(index,isLoad)
	local dic1 = CCDictionary:create()
	dic1:setObject(CCInteger:create(tonumber(index)), "1")
	dic1:setObject(CCBool:create(isLoad), "2")
	LuaController:comFunc("doResourceByCommonIndex", dic1)
end
function checkModule(path,libname)
    if package.loaded[libname] ~= nil then
        return true
    else
        local path1 = ""
        local vvv = string.split(libname, ".")
        for i,v in ipairs(vvv) do
            if string.len(v) > 0 then
                path1 = path1 .. "/" .. v
            end
        end
        if path1 ~= "" then
            path1 = path .. path1 .. ".lua" 
            if cc.FileUtils:getInstance():isFileExist(path1) == true then 
                return true
            end
        end
    end
    return false
end

local debug = false --MM: 这个默认是要关闭的哇！不要上传咯~
local package = package
local print = print
local require = require
local derequire_enable = false

function setDrequireEnable(enbale)
    if LUA_DEBUG == 1 then
        derequire_enable = enbale
    end
end


--MM: 自用，加载指定package，用于速调。
function Drequire(path)
    if LUA_DEBUG == 1 and derequire_enable then
        package.loaded[path] = nil
    end
    return require(path)
end

--MM: 自用，输出，用于检查。
function Dprint(...)
    if LUA_DEBUG == 1 then
        print(...)
    end
end


