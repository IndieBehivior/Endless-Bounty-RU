init 900 python in eb_russian:
    import json
    import re
    import renpy.exports as eb_api
    from renpy.store import config
    _data = json.loads(eb_api.file("tl/russian/eb_ru.json").read().decode("utf-8"))
    def render(value):
        key = u" ".join(value.split())
        if not key:
            return value
        result = _data.get(key)
        if not result:
            if key.startswith(u"Day: "):
                return value.replace(u"Day:", u"День:").replace(u"Gold:", u"Золото:")
            if key.startswith(u"Page "):
                return value.replace(u"Page ", u"Страница ")
            return value
        return value[:len(value)-len(value.lstrip())] + result + value[len(value.rstrip()):]
    config.replace_text = render
    for _b in (True, False):
        for _i in (True, False):
            config.font_replacement_map[("Pixeltype.ttf", _b, _i)] = ("DejaVuSans.ttf", _b, _i)
    config.ftfont_scale["DejaVuSans.ttf"] = 0.50

init offset = 40
screen main_menu():
    
    
    
    add "bg_sky"
    add "bg_stars"
    add "bobbers"
    add "title_clouds"
    add "bg_cliff"

    if persistent.ger_good_end == True:
        add "end_gerald"
    if persistent.karth_good_end == True and persistent.loz_good_end == True and persistent.ger_good_end == True:
        add "end_drok3"
    else:
        add "end_drok"
    if persistent.loz_good_end == True:
        add "end_loz"
    if persistent.karth_good_end == True:
        add "end_karth"
    
        
    add "fg_title"
    
    add "images/title/title.png":
        xpos 0.62
        ypos 0.1
        
    textbutton "Новая игра":
        xpos 0.715
        ypos 0.45
        xysize (285, 54)
        background Solid("#291d30ed")
        hover_background Solid("#754327")
        text_font "DejaVuSans-Bold.ttf"
        text_size 24
        text_color "#ffebbd"
        text_hover_color "#ffffff"
        text_xalign 0.5
        text_yalign 0.5
        action Start()
            
    textbutton "Загрузить":
        xpos 0.715
        ypos 0.55
        xysize (285, 54)
        background Solid("#291d30ed")
        hover_background Solid("#754327")
        text_font "DejaVuSans-Bold.ttf"
        text_size 24
        text_color "#ffebbd"
        text_hover_color "#ffffff"
        text_xalign 0.5
        text_yalign 0.5
        action ShowMenu("load")
            
        
    if persistent.ger_good_end == True or persistent.loz_good_end == True or persistent.karth_good_end == True or persistent.replay_dt_1 == True or persistent.replay_dt_2 == True or  persistent.replay_dt_3 == True or persistent.replay_bj == True or persistent.replay_ww_sex == True or persistent.replay_hj == True or persistent.replay_loz_frot == True:    
        
        textbutton "Галерея":
            xpos 0.715
            ypos 0.65
            xysize (285, 54)
            background Solid("#291d30ed")
            hover_background Solid("#754327")
            text_font "DejaVuSans-Bold.ttf"
            text_size 24
            text_color "#ffebbd"
            text_hover_color "#ffffff"
            text_xalign 0.5
            text_yalign 0.5
            action Jump("extras_scenes")
            
        textbutton "Настройки":
            xpos 0.715
            ypos 0.75
            xysize (285, 54)
            background Solid("#291d30ed")
            hover_background Solid("#754327")
            text_font "DejaVuSans-Bold.ttf"
            text_size 24
            text_color "#ffebbd"
            text_hover_color "#ffffff"
            text_xalign 0.5
            text_yalign 0.5
            action ShowMenu("preferences")
        
        textbutton "Выход":
            xpos 0.715
            ypos 0.85
            xysize (285, 54)
            background Solid("#291d30ed")
            hover_background Solid("#754327")
            text_font "DejaVuSans-Bold.ttf"
            text_size 24
            text_color "#ffebbd"
            text_hover_color "#ffffff"
            text_xalign 0.5
            text_yalign 0.5
            action Quit()
            
        
    else:
        
        textbutton "Настройки":
            xpos 0.715
            ypos 0.65
            xysize (285, 54)
            background Solid("#291d30ed")
            hover_background Solid("#754327")
            text_font "DejaVuSans-Bold.ttf"
            text_size 24
            text_color "#ffebbd"
            text_hover_color "#ffffff"
            text_xalign 0.5
            text_yalign 0.5
            action ShowMenu("preferences")
        
        textbutton "Выход":
            xpos 0.715
            ypos 0.75
            xysize (285, 54)
            background Solid("#291d30ed")
            hover_background Solid("#754327")
            text_font "DejaVuSans-Bold.ttf"
            text_size 24
            text_color "#ffebbd"
            text_hover_color "#ffffff"
            text_xalign 0.5
            text_yalign 0.5
            action Quit()
            
    
    
            
    

    ## This ensures that any other menu screen is replaced.
    
    
    tag menu
